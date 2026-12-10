import QtQuick
import Quickshell
import "OMADOCKS_TEST_MODULE" as Dock
ShellRoot {
  id: root
  property var errors: []
  property int dockChanges: 0
  property int barChanges: 0
  property int contextChanges: 0
  property int toolbarChanges: 0
  property int toolbarContextChanges: 0
  function check(ok, message) { if (!ok) errors.push(message) }
  function find(item, name) {
    if (!item) return null
    if (item.length !== undefined) { for (var n=0;n<item.length;n++) { var found=find(item[n],name); if(found) return found }; return null }
    if (item.objectName === name) return item
    var children = item.children || []
    for (var i=0;i<children.length;i++) { var result=find(children[i],name); if(result) return result }
    return null
  }
  Dock.SettingsPopup {
    id: settings
    allEntries: [{id:"Oracle", name:"Oracle", pinned:false, barPinned:true, iconSource:""}]
    onBarFavoritesPicked: function(value) { barFavorites = value }
    onShowToolbarPicked: function(value) { showToolbar = value }
    onAppPicked: root.dockChanges++
    onBarAppPicked: root.barChanges++
    onToolbarAppPicked: root.toolbarChanges++
  }
  Dock.IconContextMenu {
    id: menu
    running: true
    onBarPinToggled: root.contextChanges++
    onToolbarPinToggled: root.toolbarContextChanges++
  }
  Timer {
    interval: 300; running: true
    onTriggered: {
      settings.activeTab=1; settings.selectedIndex=0; settings.activateSelected()
      root.check(root.dockChanges===1 && root.barChanges===0,"dock selection reached bar favorites")
      settings.activeTab=3; settings.selectedIndex=0; settings.activateSelected()
      root.check(root.dockChanges===1 && root.barChanges===1,"bar selection changed dock pins")
      settings.filterText="missing-app"; settings.selectedIndex=-1; settings.activateSelected()
      root.check(root.barChanges===1,"empty selection changed bar favorites")
      var button=root.find(settings.contentItem,"chooseBarFavorites")
      root.check(!!button,"favorites chooser missing from existing configuration menu")
      if(button) { settings.activeTab=0; button.clicked(); root.check(settings.activeTab===3,"settings button did not open bar selection") }
      var favoritesVisibility = root.find(settings.contentItem, "settingsFavoritesVisibility")
      var toolbarVisibility = root.find(settings.contentItem, "settingsToolbarVisibility")
      var tabVisibility = root.find(settings.contentItem, "tabVisibility")
      settings.activeTab = 0
      favoritesVisibility.clicked()
      toolbarVisibility.clicked()
      settings.activeTab = 3
      root.check(tabVisibility.checked, "favorites tab must reflect main settings")
      tabVisibility.clicked()
      settings.activeTab = 4
      root.check(!tabVisibility.checked, "Toolbar tab must reflect main settings")
      tabVisibility.clicked()
      settings.activeTab = 0
      root.check(!favoritesVisibility.checked && toolbarVisibility.checked, "tab switches must update main settings independently")
      var action=root.find(menu.contentItem,"barFavoriteAction")
      root.check(!!action,"context action missing")
      if(action) {
        root.check(action.label==="Add to bar favorites","missing add label")
        action.activated()
        root.check(root.contextChanges===1,"context action did not emit bar pin toggle")
        menu.barPinned=true
        root.check(action.label==="Remove from bar favorites","missing remove label")
      }
      settings.filterText=""; settings.activeTab=4; settings.selectedIndex=0; settings.activateSelected()
      root.check(root.toolbarChanges===1 && root.barChanges===1 && root.dockChanges===1,"Toolbar selection crossed groups")
      var toolbarAction=root.find(menu.contentItem,"toolbarAction")
      root.check(!!toolbarAction,"Toolbar context action missing")
      if(toolbarAction) {
        root.check(toolbarAction.label==="Adicionar à Toolbar","Toolbar add label")
        toolbarAction.activated()
        root.check(root.toolbarContextChanges===1,"Toolbar toggle not emitted")
        menu.toolbarPinned=true
        root.check(toolbarAction.label==="Remover da Toolbar","Toolbar remove label")
      }
      console.log("QA_BAR_RESULT " + JSON.stringify(root.errors))
      Qt.quit()
    }
  }
}
