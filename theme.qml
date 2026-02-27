import QtQuick 2.15
import QtGraphicalEffects 1.12
import QtMultimedia 5.9
import SortFilterProxyModel 0.2

import 'components' as Components

FocusScope {
    id: root  
    
    Timer {
        id: timer
    }

    function delay(delayTime, cb) {
        timer.interval = delayTime;
        timer.repeat = false;
        timer.triggered.connect(cb);
        timer.start();
    }

    Component.onCompleted: { 
        currentHomeIndex = api.memory.get('homeIndex') ?? 0
        currentCollectionIndex = api.memory.get('currentCollectionIndex') ?? 0
        currentPage = api.memory.get('currentPage') ?? 'HomePage'
        collectionListIndex = api.memory.get('collectionListIndex') ?? 0
        collectionSortMode = api.memory.get('collectionSortMode') ?? "sortBy"
        collectionSortDirection =  api.memory.get('collectionSortDirection') ?? 0
        collectionFilterMode =  api.memory.get('collectionFilterMode') ?? "all"
        collectionShowAllItems =  api.memory.get('collectionShowAllItems') ?? false
        startSound.play()
    }

    // Collection index
    property var currentCollectionIndex : 0
    property var currentCollection: {
        return allSystems.get(currentCollectionIndex)
    }
  
    function setCollectionIndex(index) {
        //setCollectionListIndex(0)
        api.memory.set('currentCollectionIndex', index)
        currentCollectionIndex = index
    }

    // Collection list index
    property var collectionListIndex : 0
    function setCollectionListIndex(index) {
        api.memory.set('collectionListIndex', index)
        collectionListIndex = index
    }

    // Collection list index
    property var collectionShowAllItems : false
    function setCollectionShowAllItems(show) {
        api.memory.set('collectionShowAllItems', show)
        collectionShowAllItems = show
    }

    // Games index
    property var currentGameIndex: 0
    property var currentGame: {return currentCollection.games.get(currentGameIndex)}
  
    // Main homepage index
    property var currentHomeIndex: 0

    // Collection sort mode
    // Collection list index
    property var collectionSortMode : "sortBy"
    property var collectionSortDirection : 0
    property var collectionFilterMode : "all"
    property var currentTheme : "dark"
    
    function setCollectionSortMode(sortMode) {
        api.memory.set('collectionSortMode', sortMode)
        
        var direction = collectionSortDirection == 0 ? 1 : 0
        if (collectionSortMode != sortMode || sortMode == "lastPlayed" || sortMode == "rating")  { 
        
            switch (sortMode) {
                case "sortBy": {
                    direction = 0
                    break
                }
                case "lastPlayed": {
                    direction = 1
                    break
                }
                case "rating": {
                    direction = 1
                    break
                }
                case "release": {
                    direction = 0
                    break
                }
            }
        }

        collectionSortDirection = direction
        collectionSortMode = sortMode        
        api.memory.set('collectionSortDirection', direction)
    }

    function setCollectionFilterMode(filterMode) {
        api.memory.set('collectionFilterMode', filterMode)
        collectionFilterMode = filterMode        
    }

    function setHomeIndex(index) {
        setCollectionListIndex(0)
        api.memory.set('homeIndex', index)
        currentHomeIndex = index
    }
  
    property var androidCollection: {
        return api.collections.get(0)
    }
  
    property var currentPage : 'HomePage';
    function setCurrentPage(page) {
        api.memory.set('currentPage', page)
        currentPage = page
    }

    function setCurrentTheme(theme) {
        currentTheme = theme
    }

    property bool isDimmed: false

    Timer {
        id: screensaverTimer
        interval: 30000 // 30 secs
        running: true
        repeat: false
        onTriggered: isDimmed = true
    }

    function resetScreensaver(event) {
        screensaverTimer.restart()
        if (isDimmed) {
            isDimmed = false
            if (event) event.accepted = true
            return true
        }
        return false
    }

    property var currentGameDetail : null
    property var currentGameDetailIndex : 0
    property var isShowingGameDetail : false
    function showGameDetail(game, index) {                
        if (game) {
            forwardSound.play()
            currentGameDetail = game
            currentGameDetailIndex = index
            isShowingGameDetail = true
        } else {
            backSound.play()
            isShowingGameDetail = false
        }
    }

    // When the game is launching
    property var launchingGame : false
    function startGame(game, index) {
        currentGameIndex = index
        setCollectionListIndex(index)       
        launchSound.play()
        launchingGame = true
        delay(400, function() {
            game.launch()
        })  
    }
    
    property var systemColor: {
        if (currentPage === 'GamesPage') {
            return systemColors[currentCollection.shortName] || "#000000" 
        } else if (currentPage === 'HomePage' && currentHomeIndex == 0) {
            return systemColors[allSystems.get(currentCollectionIndex).shortName] || "#000000"
        } else {
            if (currentTheme == 'dark') {
                return "#ffffff"
            } else {
                return "#000000"
            }
        }
    }

    property var backgroundColor: {
        if (currentTheme === 'light') return lightTheme.background

        if (currentPage === 'GamesPage') {
            return systemColors[currentCollection.shortName] || darkTheme.background
        } else if (currentPage === 'HomePage' && currentHomeIndex == 0) {
            return systemColors[allSystems.get(currentCollectionIndex).shortName] || darkTheme.background
        } else {
            return darkTheme.background
        }
    }

    property var lightTheme : {
        "background"         : "#F3F3F3",
        "text"               : "#70000000",
        "title"              : "#444",
        "footerText"         : "#9B9B9B",
        "navBorder"          : "#20000000",
        "separator"          : "#10000000",
        "headerText"         : "#9B9B9B",
        "headerLinkText"     : "#60000000",
        "headerLinkActive"   : "#ffffff",
        "headerLinkSelected" : "#000000",
        "bodyText"           : "#333333",
        "buttonSelected"     : "#000000",
        "buttonUnselected"   : "#ffffff",
        "listRowColor"       : "#333333",
        "listText"           : "#333333",
        "listTextSelected"   : "#ffffff",              
    }

    property var darkTheme : {
        "background"         : "#000000",
        "text"               : "#70ffffff",
        "title"              : "#fff",
        "footerText"         : "#70ffffff",
        "headerText"         : "#70ffffff",
        "navBorder"          : "#15ffffff",
        "separator"          : "#15ffffff",
        "headerLinkText"     : "#60ffffff",
        "headerLinkActive"   : "#ffffff",
        "headerLinkSelected" : "#ffffff",
        "bodyText"           : "#60ffffff",    
        "buttonSelected"     : "#ffffff",
        "buttonUnselected"   : "#2F2F2F",    
        "listRowColor"       : "#333333",
        "listText"           : "#60ffffff",
        "listTextSelected"   : "#ffffff",      
    }

    property var theme : {
        return (currentTheme == "light") ? lightTheme : darkTheme
    } 
    
    property var systemColorsLight : {
        "gg"           : "#3B5BA9", // Muted Deep Sea
        "gamegear"     : "#8D6E63", // Warm Earthy Clay
        "snes"         : "#B71C1C", // Muted Lavender-Slate
        "ngp"          : "#7E57C2",
        "genesis"      : "#B3484D",
        "megadrive"    : "#E65100",
        "neogeo"       : "#004D40",
        "mame"         : "#1A237E",
        "arcade"       : "#B71C1C",
        "rpi"          : "#C51162",
        "android"      : "#558B2F", // Leafy Sage
        "mastersystem" : "#3949AB", // Deep Indigo
        "neogeocd"     : "#C0A020", // Ochre Gold
        "gb"           : "#004D40",
        "gba"          : "#1A237E", // Deep Violet
        "gbc1"         : "#AD1457", // Muted Raspberry
        "gbc"          : "#4A148C", // Plum
        "pcengine"     : "#BF6E4E", // Burnt Orange
        "tg16"         : "#BF6E4E",
        "nes"          : "#A14E68", // Dusty Rose/Mauve
        "n64"          : "#C65A5A", // Soft Brick
        "nds"          : "#BC9E30", // Raw Sienna
        "psx"          : "#9E8E50", // Muted Brass
        "sega32x"      : "#512DA8", // Deep Amethyst
        "segacd"       : "#880E4F", // Dark Maroon
        "saturn"       : "#1A237E", // Midnight Navy
        "dreamcast"    : "#1A237E",
        "psp"          : "#4A148C", // Deep Purple
        "default"      : "#C51162",
        "system"       : "#212121", // Off-Black
    }

    property var systemColorsDark : {
        "gg"           : "#ADC6FF", // Soft Sky
        "gamegear"     : "#D7CCC8", // Warm Sand
        "snes"         : "#410002", // Pale Lavender
        "ngp"          : "#D1BCFF",
        "genesis"      : "#FFB3B4", // Soft Salmon
        "megadrive"    : "#2B1700",
        "neogeo"       : "#00201A",
        "mame"         : "#000151",
        "arcade"       : "#410002",
        "rpi"          : "#3F001D",
        "android"      : "#C5E1A5", // Pale Pistachio
        "mastersystem" : "#C5CAE9", // Periwinkle
        "neogeocd"     : "#FFE082", // Wheat
        "gb"           : "#00201A",
        "gba"          : "#000151", // Light Mauve
        "gbc1"         : "#F48FB1", // Flamingo
        "gbc"          : "#21005D",
        "pcengine"     : "#FFCCBC", // Apricot
        "tg16"         : "#FFCCBC",
        "nes"          : "#F4B5C6", // Dusty Pink
        "n64"          : "#FFBABA", // Pale Red
        "nds"          : "#FFF59D", // Pale Gold
        "psx"          : "#E6EE9C", // Pale Olive
        "sega32x"      : "#D1C4E9", // Light Purple
        "segacd"       : "#F06292", // Candy Pink
        "saturn"       : "#9FA8DA", // Cool Blue
        "dreamcast"    : "#000151",
        "psp"          : "#CE93D8", // Light Violet
        "default"      : "#3F001D",
        "system"       : "#E3E2E6", // Off-White
    }

    property var systemColors: {
        return (currentTheme == "light") ? systemColorsLight : systemColorsDark
    }

    property var systemCompanies: {
        "dreamcast"  : "Sega",
        "gg"         : "Sega",
        "gamegear"   : "Sega",
        "genesis"    : "Sega",
        "megadrive"  : "Sega",
        "segacd"  : "Sega",
        "megacd"  : "Sega",
        "mastersystem"  : "Sega",
        "sega32x"  : "Sega",
        "saturn"   : "Sega",
        "neogeo"   : "SNK",
        "neogeocd" : "SNK",
        "ngp"      : "SNK",
        "gb"       : "Nintendo",
        "gba"      : "Nintendo",
        "gbc"      : "Nintendo",
        "snes"     : "Nintendo",
        "nes"      : "Nintendo",
        "n64"      : "Nintendo",
        "nds"      : "Nintendo",
        "pcengine" : "NEC",
        "tg16"     : "NEC",
        "psx"      : "Sony",
        "psp"      : "Sony"
    }

    property var layoutScreen : {
        "width": parent.width,
        "height": parent.height,
        "background": theme.background,      
    }


    property var layoutHeader : {
        "width": layoutScreen.width,
        "height": 55,
        "background": "transparent",
    }


    property var layoutFooter : {
        "width": layoutScreen.width,
        "height": 55,
        "background": "transparent",
        
    }    

    property var layoutContainer : {
        "width": layoutScreen.width,
        "height": parent.height - layoutHeader.height - layoutHeader.height,
        "background": "transparent",
        
    }   
 
    function navigate(page){
        setCurrentPage(page)
        if (page == 'HomePage') {
            backSound.play()
        } else {
            forwardSound.play()
        }
        if (page == 'GamesPage') {
           gamesPage.onShow()
        }
    }
  
    function checkToggleTheme(event) {
        if (api.keys.isFilters(event)) {
            setCurrentTheme(currentTheme == 'light' ? 'dark' : 'light')
            event.accepted = true;
            return true;
        }
        return false;
    }
   
    Keys.onPressed: {
        if (resetScreensaver(event)) return
        checkToggleTheme(event)
    }  

    //Sounds
    SoundEffect {
        id: backSound
        source: "assets/sound/sound-back.wav"
        volume: 0.5
    }   

    //Sounds
    SoundEffect {
        id: forwardSound
        source: "assets/sound/sound-forward.wav"
        volume: 0.5
    }   

    SoundEffect {
        id: navSound
        source: "assets/sound/sound-click2.wav"
        volume: 1.0
    }   

    SoundEffect {
        id: launchSound
        source: "assets/sound/sound-launch.wav"
        volume: 0.35
    }      

    SoundEffect {
        id: startSound
        source: "assets/sound/sound-start.wav"
        volume: 0.35
    }           
    
    property int lastPlayedMaximum: {
        if (allLastPlayed.count >= 50) {
            return 50
        } else {
            return allLastPlayed.count
        }
    }

    SortFilterProxyModel {
        id: allSystems
        sourceModel: api.collections
        filters: ValueFilter { roleName: "name"; value: "Android"; inverted: true; }
    }

    SortFilterProxyModel {
        id: allFavorites
        sourceModel: api.allGames
        filters: ValueFilter { roleName: "favorite"; value: true; }
    }

    SortFilterProxyModel {
        id: allRecentlyPlayed
        sourceModel: api.allGames
        filters: ValueFilter { roleName: "lastPlayed"; value: ""; inverted: true; }
        sorters: RoleSorter { roleName: "lastPlayed"; sortOrder: Qt.DescendingOrder }
    }

    SortFilterProxyModel {
        id: filterLastPlayed
        sourceModel: allRecentlyPlayed
        filters: IndexFilter { maximumIndex: lastPlayedMaximum }
    }

    SortFilterProxyModel {
        id: currentFavorites
        sourceModel: currentCollection.games
        filters: ValueFilter { roleName: "favorite"; value: true; }
    }

    SortFilterProxyModel {
        id: currentCollectionGamesSortedFiltered
        sourceModel: currentCollection.games
        sorters: RoleSorter { roleName: collectionSortMode; sortOrder: collectionSortDirection == 0 ? Qt.AscendingOrder : Qt.DescendingOrder }
        filters: ValueFilter { roleName: "favorite"; value: true; inverted: false; enabled: collectionFilterMode == "favorites" }
    }

    SortFilterProxyModel {
        id: currentCollectionGamesSorted
        sourceModel: currentCollection.games
        sorters: RoleSorter { roleName: collectionSortMode; sortOrder: collectionSortDirection == 0 ? Qt.AscendingOrder : Qt.DescendingOrder }
    }

    /**
        Screensaver Dimming Overlay (Starfield)
    */
    Components.Starfield {
        id: screensaver_overlay
        anchors.fill: parent
        opacity: isDimmed ? 1.0 : 0.0
        running: isDimmed
        z: 10001
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: 500 } }
    }

    // Primary UI
    Rectangle {
        id: app
        color: backgroundColor
        Behavior on color { ColorAnimation { duration: 335 } }
        width: layoutScreen.width
        height: layoutScreen.height
        anchors.top: parent.top

        Components.Starfield {
            id: background_starfield
            anchors.fill: parent
            z: -1
            opacity: (currentTheme === "dark" && !isDimmed) ? 0.4 : 0.0
            running: opacity > 0
            visible: opacity > 0
            speedMultiplier: 1.0
            starDensity: 0.95
            Behavior on opacity { NumberAnimation { duration: 500 } }
        }

        // Home Page
        Components.HomePage {
            visible: currentPage === 'HomePage' ? 1 : 0 ;
        }

        // Games Page
        Components.GamesPage {
            id: gamesPage
            visible: currentPage === 'GamesPage' ? 1 : 0 ;
            opacity: 1.0
            transitions: Transition {
                NumberAnimation { properties: "opacity"; easing.type: Easing.InCubic; duration: 200  }
            }             

         
        } 

        // Game Detail
        Component {
            id: gameDetail           
            Components.GameDetail {
                //visible: isShowingGameDetail         
                id: gameDetailContentView
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.left: parent.left
                anchors.rightMargin: 0
                anchors.leftMargin: 0
                opacity: 1.0
                active: isShowingGameDetail
                game: currentGameDetail

                transitions: Transition {
                    NumberAnimation { properties: "opacity"; easing.type: Easing.OutCubic; duration: 1600  }
                } 

            }

        }

        Loader  {
            id: gameDetailLoader
            focus: isShowingGameDetail
            active:  isShowingGameDetail
            anchors.fill: parent
            sourceComponent: gameDetail
            asynchronous: false
        }   
          
    }   

    /**
        Loading Game Overlay
    */
    Rectangle {
        id: loading_overlay
        opacity: 0.0
        color: "#000000"
        anchors {
            fill: parent
        }
        states: [ 

            State{
                name: "default"; when: !launchingGame
                PropertyChanges { target: loading_overlay; opacity: 0.0}
            },

            State{
                name: "active"; when: launchingGame
                PropertyChanges { target: loading_overlay; opacity: 1.0}
            }

        ]

        transitions: Transition {
            NumberAnimation { properties: "opacity"; easing.type: Easing.Out; duration: 350  }
        }            
        z: 2002
    }          
}
