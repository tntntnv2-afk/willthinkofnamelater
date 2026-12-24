function Library:Unload()
	if Library.Unloaded then
		return
	end
	pcall(U.saveNow)
	Library.Unloaded = true
	Library.unloaded = true
	for _, fn in ipairs(U.unload) do
		pcall(fn)
	end
	U.capture = nil
	for _, loop in ipairs(U.loops) do
		pcall(function()
			loop:Cancel()
		end)
	end
	for _, close in pairs(U.popups) do
		pcall(close)
	end
	for _, connection in ipairs(U.connections) do
		pcall(function()
			connection:Disconnect()
		end)
	end
	if U.gui then
		pcall(function()
			U.gui:Destroy()
		end)
	end
	if U.notifyGui then
		pcall(function()
			U.notifyGui:Destroy()
		end)
	end
	if genv.Vesper == Library then
		genv.Vesper = nil
	end
end

Library.Kit = U
return Library
