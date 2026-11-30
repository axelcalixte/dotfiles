local service = {
	pattern = "(.*)src/main/java/(.*)/([%w_]+)Service%.java$",
	target = {
		{ target = "%1src/main/java/%2/%3ServiceImpl.java", context = "impl" },
		{ target = "%1src/test/java/%2/%3ServiceTest.java", context = "test" },
		{ target = "%1src/test/java/%2/%3ServiceImplTest.java", context = "test" },
	},
}

local service_impl = {
	pattern = "(.*)src/main/java/(.*)/([%w_]+)ServiceImpl%.java$",
	target = {
		{ target = "%1src/main/java/%2/%3Service.java", context = "service" },
		{ target = "%1src/test/java/%2/%3ServiceImplTest.java", context = "test" },
		{ target = "%1src/test/java/%2/%3ServiceTest.java", context = "test" },
	},
}

local service_test = {
	pattern = "(.*)src/test/java/(.*)/([%w_]+)ServiceTest%.java$",
	target = {
		{ target = "%1src/main/java/%2/%3Service.java", context = "service" },
		{ target = "%1src/main/java/%2/%3ServiceImpl.java", context = "impl" },
	},
}

local service_impl_test = {
	pattern = "(.*)src/test/java/(.*)/([%w_]+)ServiceImplTest%.java$",
	target = {
		{ target = "%1src/main/java/%2/%3Service.java", context = "service" },
		{ target = "%1src/main/java/%2/%3ServiceImpl.java", context = "impl" },
	},
}

local function single(type_name, test_suffix)
	return {
		{
			pattern = "(.*)src/main/java/(.*)/([%w_]+)" .. type_name .. "%.java$",
			target = { { target = "%1src/test/java/%2/%3" .. type_name .. test_suffix .. ".java", context = "test" } },
		},
		{
			pattern = "(.*)src/test/java/(.*)/([%w_]+)" .. type_name .. test_suffix .. "%.java$",
			target = { { target = "%1src/main/java/%2/%3" .. type_name .. ".java", context = type_name:lower() } },
		},
	}
end

local controller = single("Controller", "Test")
local mapper = single("Mapper", "Test")
local repository = single("Repository", "Test")

return {
	service,
	service_impl,
	service_test,
	service_impl_test,
	controller[1],
	controller[2],
	mapper[1],
	mapper[2],
	repository[1],
	repository[2],
}
