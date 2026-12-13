local M = {}

function M.hello(who)
	if who == nil then
		who = "World"
	end
	print(("Hello, %s!"):format(who))
end

return M
