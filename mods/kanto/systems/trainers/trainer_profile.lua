local classes = require("data.classes")
-- Black reads AI and prize money from the native record.
-- Defaults follow the common single-battle values for the class in Black.
local defaults = {
    [2]={1,4}, [3]={0,4}, [4]={5,5}, [5]={5,5}, [classes.sailor]={1,8}, [classes.bugCatcher]={1,4},
    [classes.camper]={1,4}, [classes.youngster]={1,4}, [8]={1,10}, [9]={1,10},
    [17]={5,12}, [18]={5,12}, [24]={7,15}, [25]={7,15}, [26]={1,10}, [27]={1,6}, [28]={1,6},
    [29]={1,8}, [30]={1,8}, [31]={1,8}, [32]={1,8}, [33]={1,12},
    [35]={5,8}, [36]={5,8}, [classes.rocketMale]={1,10}, [42]={1,40}, [44]={1,10}, [46]={5,12}, [49]={7,15},
    [50]={7,15}, [51]={3,8}, [52]={5,12}, [57]={1,6}, [64]={3,8},
    [65]={1,8}, [72]={1,8}, [74]={1,8}, [76]={1,50}, [classes.rocketFemale]={1,10},
    [84]={1,4}, [85]={1,4},
}
return defaults
