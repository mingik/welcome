path = require 'path'

module.exports =
  configDefaults:
    showOnStartup: true

  activate: ->
    atom.commands.add 'atom-workspace', 'welcome:show-welcome-buffer', => @show()
    if atom.config.get('welcome.showOnStartup')
      @show()
      atom.config.set('welcome.showOnStartup', false)

  show: ->
    atom.workspace.open path.join(__dirname, 'welcome.md')
