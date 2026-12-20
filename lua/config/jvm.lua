local home = vim.fn.stdpath('data') .. '/jvm'
local jdk = home .. '/jdk'
local markers = {
    { 'settings.gradle', 'settings.gradle.kts', 'gradlew', 'mvnw' },
    { 'build.gradle', 'build.gradle.kts', 'pom.xml' },
    '.git',
}

local function project(buf, on_dir)
    local file = vim.api.nvim_buf_get_name(buf)
    on_dir(vim.fs.root(buf, markers) or vim.fs.dirname(file))
end

local function gradle_classpath(root)
    local cache = vim.env.GRADLE_USER_HOME or vim.fn.expand('~/.gradle')
    local version = '9.1.0'
    local wrapper = root .. '/gradle/wrapper/gradle-wrapper.properties'
    if vim.fn.filereadable(wrapper) == 1 then
        local props = table.concat(vim.fn.readfile(wrapper), '\n')
        version = props:match('gradle%-(%d[%d%.]*)%-') or version
    end
    local lib = vim.fn.glob(cache .. '/wrapper/dists/gradle-' .. version
        .. '-*/*/gradle-' .. version .. '/lib', false, true)[1]
    if not lib and vim.env.GRADLE_HOME then lib = vim.env.GRADLE_HOME .. '/lib' end
    if not lib then return {} end
    return vim.fn.globpath(lib .. ',' .. lib .. '/plugins', 'gradle-*.jar', false, true)
end

return function(caps)
    vim.lsp.config['jdtls'] = {
        filetypes = { 'java' },
        root_dir = project,
        capabilities = caps,
        cmd = function(dispatchers, config)
            local data = vim.fn.stdpath('cache') .. '/jdtls/' .. vim.fn.sha256(config.root_dir)
            return vim.lsp.rpc.start({ home .. '/jdtls/bin/jdtls', '-data', data },
                dispatchers, { cwd = config.root_dir, env = { JAVA_HOME = home .. '/jdk25' } })
        end,
        settings = { java = { completion = { enabled = true } } },
    }

    vim.lsp.config['groovyls'] = {
        filetypes = { 'groovy' }, -- Includes Gradle's Groovy DSL
        root_dir = project,
        capabilities = caps,
        cmd = { jdk .. '/bin/java', '-jar', home .. '/groovy.jar' },
        before_init = function(_, config)
            config.settings.groovy = { classpath = gradle_classpath(config.root_dir) }
        end,
        settings = {},
    }
end
