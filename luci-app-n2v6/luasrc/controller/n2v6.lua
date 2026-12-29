-- N2V6 Luci configuration page. Made by 981213

module("luci.controller.ntwon", package.seeall)

function index()
	if not nixio.fs.access("/etc/config/n2v6") then
		return
	end

	entry({"admin", "services"}, firstchild(), "智能服务", 45).dependent = false

	local page = entry({"admin", "services", "n2v6"}, cbi("n2v6"), _("N2V6组网"), 45)
	page.dependent = true
	page.acl_depends = { "luci-app-n2v6" }
	entry({"admin", "services", "n2v6", "setting"}, cbi("n2v6"), _("配置"), 47).leaf=true
	entry({"admin", "services", "n2v6", "n2v6_status"}, call("act_status"))
	entry({"admin", "services", "n2v6", "n2v6_log"}, form("ntwon_log"), _("日志"), 48).leaf = true
	entry({"admin", "services", "n2v6", "get_log"}, call("get_log"), nil).leaf = true
	entry({"admin", "services", "n2v6", "clear_log"}, call("clear_log")).leaf = true
end

function act_status()
	local sys  = require "luci.sys"
	local e = { }
	e.running = sys.call("pidof edge6 >/dev/null") == 0
	luci.http.prepare_content("application/json")
	luci.http.write_json(e)
end
function get_log()
    local log = ""
    local files = {"/var/log/n2v6.log"}
    for i, file in ipairs(files) do
        if luci.sys.call("[ -f '" .. file .. "' ]") == 0 then
            log = log .. luci.sys.exec("cat " .. file)
        end
    end
    luci.http.write(log)
end

function clear_log()
	luci.sys.call("echo '' >/var/log/n2v6.log")
end
