
module("luci.controller.hxwan", package.seeall)

function index()
	if not nixio.fs.access("/etc/config/hxwan") then
		return
	end
                  
        entry({"admin", "services", "hxwan"}, alias("admin", "services", "hxwan", "hxwan"),_("HXSDWAN"), 44).dependent = true
	entry({"admin", "services", "hxwan", "hxwan"}, cbi("hxwan"),_("HXSDWAN"), 45).leaf = true
	entry({"admin", "services", "hxwan", "hxwan_status"}, call("act_status"))
	entry({"admin", "services",  "hxwan",  "hxwan_log"}, form("hxwan_log"),_("客户端日志"), 46).leaf = true
	entry({"admin", "services", "hxwan", "get_log"}, call("get_log")).leaf = true
	entry({"admin", "services", "hxwan", "clear_log"}, call("clear_log")).leaf = true
	entry({"admin", "services", "hxwan", "hx_log2"}, form("hx_log2"),_("服务端日志"), 47).leaf = true
	entry({"admin", "services", "hxwan", "get_log2"}, call("get_log2")).leaf = true
	entry({"admin", "services", "hxwan", "clear_log2"}, call("clear_log2")).leaf = true

end

function act_status()
	local sys  = require "luci.sys"
	local e = { }
	e.running = sys.call("pidof hx-wan >/dev/null") == 0
	luci.http.prepare_content("application/json")
	luci.http.write_json(e)
end
function get_log()
    local log = ""
    local files = {"/tmp/hxwan.log"}
    for i, file in ipairs(files) do
        if luci.sys.call("[ -f '" .. file .. "' ]") == 0 then
            log = log .. luci.sys.exec("cat " .. file)
        end
    end
    luci.http.write(log)
end

function clear_log()
	luci.sys.call("echo '' >/var/log/hxwan_log.log")
end
