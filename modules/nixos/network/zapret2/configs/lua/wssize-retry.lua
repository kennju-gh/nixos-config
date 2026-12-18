local budgets, budget_count = {}, 0
local reset_limit, reset_period, destination_limit = 8, 10, 256

local function allow_reset(desync)
    local dis, now = desync.dis, os.time()
    local dst = dis.ip and dis.ip.ip_dst or dis.ip6 and dis.ip6.ip6_dst
    local hostname = desync.track.hostname

    if not dst or type(hostname) ~= "string" or hostname == "" then return false end
    for key, entry in pairs(budgets) do
        if now < entry.start or now - entry.start >= reset_period then
            budgets[key], budget_count = nil, budget_count - 1
        end
    end

    local key = tostring(#dst) .. ":" .. dst .. tostring(dis.tcp.th_dport)
    local entry = budgets[key]

    if not entry then
        if budget_count >= destination_limit then return false end
        entry = {start = now, count = 0}
        budgets[key], budget_count = entry, budget_count + 1
    end

    if entry.count >= reset_limit then return false end
    entry.count = entry.count + 1
    return true
end

function wssize_first_retry(ctx, desync)
    local dis, track = desync.dis, desync.track
    local tcp = dis.tcp

    if not ctx or not b_ipcache_hostname or not tcp or not track or
       not track.lua_state or dis.frag or dis.frag_off then return end

    if not desync.outgoing then
        instance_cutoff(ctx, false)
        return
    end

    local state = track.lua_state.wssize_first_retry
    if state and (state.syn_seen or state.failed) then
        instance_cutoff(ctx)
        return
    end

    local is_syn = bitand(tcp.th_flags, TH_SYN + TH_ACK + TH_RST) == TH_SYN
    if not is_syn and (desync.l7payload ~= "tls_client_hello" or
       bitand(tcp.th_flags, TH_SYN + TH_ACK + TH_FIN + TH_RST) ~= TH_ACK or
       #(dis.payload or "") == 0) then return end

    if find_tcp_option(tcp.options, TCP_KIND_MD5) or
       find_tcp_option(tcp.options, TCP_KIND_AO) then return end

    if not state then
        state = {}
        track.lua_state.wssize_first_retry = state
    end

    if is_syn then
        state.syn_seen = true
        instance_cutoff(ctx)
        return
    end

    if state.reset_sent and os.time() - state.reset_sent_at >= 2 then
        state.failed = true
        instance_cutoff(ctx)
        return
    end

    if not state.reset_sent then
        local server = track.pos and track.pos.server and track.pos.server.tcp
        if not server or server.seq0 == nil or not allow_reset(desync) then return end

        local reset = deepcopy(dis)
        dis_reverse(reset)
        reset.payload, reset.tcp.options = "", {}
        reset.tcp.th_flags, reset.tcp.th_win = TH_RST, 0

        local in_if = (desync.ifin and desync.ifin ~= "") and desync.ifin or "lo"
        if not rawsend_dissect(reset, {ifout = in_if, fwmark = 0}) then
            state.failed = true
            instance_cutoff(ctx)
            return
        end

        state.reset_sent = true
        state.reset_sent_at = os.time()

        reset = deepcopy(dis)
        reset.payload, reset.tcp.options = "", {}
        reset.tcp.th_flags, reset.tcp.th_win = TH_RST + TH_ACK, 0
        rawsend_dissect(reset, rawsend_opts_base(desync))
    end

    execution_plan_cancel(ctx)
    return VERDICT_DROP
end

function wssize_fixer(ctx, desync)
	if not desync.dis.tcp then
		if not desync.dis.icmp then instance_cutoff_shim(ctx, desync) end
		return
	end
	if not desync.track then
		DLOG("wssize_fixer: not possible without conntrack")
		return
	end
	local verdict = VERDICT_PASS
	direction_cutoff_opposite(ctx, desync)
	if direction_check(desync) then
		if not desync.track.lua_state.wssize_fixer then desync.track.lua_state.wssize_fixer = {} end
		local st = desync.track.lua_state.wssize_fixer[desync.func_instance]
		if not st then
			st = {}
			desync.track.lua_state.wssize_fixer[desync.func_instance] = st
		end
		if not st.scale_delta then
			if desync.arg.scale then
				local scale = tonumber(desync.arg.scale)
				st.scale_delta = scale<desync.track.pos.direct.tcp.scale and (desync.track.pos.direct.tcp.scale - scale) or 0
			else
				st.scale_delta = 0
			end
		end

		if st.cutoff then
			if desync.dis.tcp.th_win>0 then
				local wsize_old = desync.dis.tcp.th_win
				desync.dis.tcp.th_win = bitlshift(wsize_old, st.scale_delta)
				if desync.dis.tcp.th_win>0xFFFF then desync.dis.tcp.th_win=0xFFFF end
				if b_debug then
					DLOG("wssize_fixer: fix winsize from "..wsize_old.." to "..desync.dis.tcp.th_win.." scale_delta "..st.scale_delta)
				end
				verdict = VERDICT_MODIFY
			end
		else
			if desync.arg.cutoff and st.cutoff_range==nil then
				local pos_parsed = pos_parse(desync.arg.cutoff)
				if not pos_parsed then
					instance_cutoff_shim(ctx, desync)
					error("wssize_fixer: invalid cutoff pos '"..desync.arg.cutoff.."'")
				end
				st.cutoff_range = {from = pos_parsed}
			end

			if wsize_rewrite(desync.dis, desync.arg) then
				verdict = VERDICT_MODIFY
			end

			local b_cutoff=false
			if #desync.dis.payload>0 and (not desync.arg.forced_cutoff or in_list(desync.arg.forced_cutoff, desync.l7payload)) then
				b_cutoff=true
				DLOG("wssize_fixer: forced cutoff")
			elseif st.cutoff_range then
				if pos_check_from(desync, st.cutoff_range) then
					b_cutoff=true
				end
			end
			if b_cutoff then
				st.cutoff_range = nil

				if st.scale_delta>0 then
					st.cutoff = true
				else
					instance_cutoff_shim(ctx, desync)
				end
			end
		end
	end
	return verdict
end
