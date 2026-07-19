try(cui.unRegisterDialogBar AutoBoneS_Toolbar_UI)catch()
try(destroyDialog AutoBoneS_SimpleParams)catch()
try(destroyDialog AutoBoneS_Toolbar_UI)catch()

global AutoBoneS_Toolbar_UI
global AutoBoneS_SimpleParams
global AutoBoneS_ToolValues
global AutoBoneS_EnsureToolValues
fn AutoBoneS_EnsureToolValues =
(
    local resetValues = false
    try(if AutoBoneS_ToolValues.count != 8 do resetValues = true)catch(resetValues = true)
    if not resetValues do
    (
        try(if (AutoBoneS_ToolValues[1] == 0 and AutoBoneS_ToolValues[2] == 0 and AutoBoneS_ToolValues[3] == 0 and AutoBoneS_ToolValues[4] == 0 and AutoBoneS_ToolValues[5] == 0) do resetValues = true)catch(resetValues = true)
    )
    if resetValues do AutoBoneS_ToolValues = #(0.25,0.45,0.72,0.48,0.72,false,false,1)
    AutoBoneS_ToolValues
)
AutoBoneS_EnsureToolValues()

global AutoBoneS_ApplyToolValues
fn AutoBoneS_ApplyToolValues =
(
    try(AutoBoneS_UI.pSoft.value=AutoBoneS_ToolValues[1])catch()
    try(AutoBoneS_UI.pGravity.value=AutoBoneS_ToolValues[2])catch()
    try(AutoBoneS_UI.pInertia.value=AutoBoneS_ToolValues[3])catch()
    try(AutoBoneS_UI.pDamping.value=AutoBoneS_ToolValues[4])catch()
    try(AutoBoneS_UI.pFollow.value=AutoBoneS_ToolValues[5])catch()
    try(AutoBoneS_UI.chkGround.checked=AutoBoneS_ToolValues[6])catch()
    try(AutoBoneS_UI.chkCollision.checked=AutoBoneS_ToolValues[7])catch()
    try(AutoBoneS_UI.ddlLoopMode.selection=AutoBoneS_ToolValues[8])catch()
)

global AutoBoneS_ShowMainUI
fn AutoBoneS_ShowMainUI =
(
    global AutoBoneS_SilentLoad = false
    try(destroyDialog AutoBoneS_UI)catch()
    try(cui.unRegisterDialogBar AutoBoneS_Toolbar_UI)catch()
    try(destroyDialog AutoBoneS_SimpleParams)catch()
    try(destroyDialog AutoBoneS_Toolbar_UI)catch()
    try(fileIn @"C:\Users\13037\Desktop\MAX-AutoBoneS\autobones_ui.ms")catch()
    AutoBoneS_ApplyToolValues()
)

global AutoBoneS_RunFromToolbar
fn AutoBoneS_RunFromToolbar =
(
    local completed = false
    local stage = "初始化参数"
    local errorText = ""
    try
    (
        AutoBoneS_EnsureToolValues()
        stage = "加载主界面脚本"
        global AutoBoneS_SilentLoad = true
        fileIn @"C:\Users\13037\Desktop\MAX-AutoBoneS\autobones_ui.ms"
        AutoBoneS_SilentLoad = false
        if AutoBoneS_UI == undefined do throw "AutoBoneS_UI 未定义"

        stage = "创建临时解算界面"
        createDialog AutoBoneS_UI pos:[-10000,-10000]

        stage = "应用工具栏参数"
        AutoBoneS_ApplyToolValues()

        stage = "调用主界面解算函数"
        execute "AutoBoneS_UI.runBakeFromToolbar()"
        completed = true
    )catch
    (
        AutoBoneS_SilentLoad = false
        try(errorText = getCurrentException() as string)catch(errorText = "未知 MAXScript 错误")
        messageBox ("工具栏解算失败阶段：" + stage + "\n\n" + errorText) title:"AutoBoneS"
    )
    try(destroyDialog AutoBoneS_UI)catch()
    completed
)

global AutoBoneS_OpenSimpleParams
fn AutoBoneS_OpenSimpleParams =
(
    AutoBoneS_EnsureToolValues()
    try(destroyDialog AutoBoneS_SimpleParams)catch()
    createDialog AutoBoneS_SimpleParams width:250 height:154 style:#(#style_titlebar,#style_sysmenu,#style_toolwindow)
)

global AutoBoneS_OpenToolbarTool
fn AutoBoneS_OpenToolbarTool kind =
(
    case kind of
    (
        1:(try(fileIn @"C:\Users\13037\Desktop\MAX-AutoBoneS\autobones_selection_set_ui.ms")catch())
        2:(try(fileIn @"C:\Users\13037\Desktop\MAX-AutoBoneS\autobones_animation_tools_ui.ms")catch())
        3:(try(fileIn @"C:\Users\13037\Desktop\MAX-AutoBoneS\autobones_collision_ui.ms")catch())
    )
)

rollout AutoBoneS_SimpleParams "简化参数" width:250 height:154
(
    label lblHint "主要参数" pos:[10,8] width:230 height:18
    label lSoft "柔软" pos:[10,35] width:42 height:18
    spinner pSoft "" pos:[55,32] width:75 range:[0,1,0.25] type:#float scale:0.05
    label lGravity "重力" pos:[135,35] width:42 height:18
    spinner pGravity "" pos:[180,32] width:60 range:[0,1,0.45] type:#float scale:0.05
    label lInertia "惯性" pos:[10,65] width:42 height:18
    spinner pInertia "" pos:[55,62] width:75 range:[0,1,0.72] type:#float scale:0.05
    label lDamping "阻尼" pos:[135,65] width:42 height:18
    spinner pDamping "" pos:[180,62] width:60 range:[0,1,0.48] type:#float scale:0.05
    label lFollow "跟随" pos:[10,95] width:42 height:18
    spinner pFollow "" pos:[55,92] width:75 range:[0,1,0.72] type:#float scale:0.05
    checkBox chkGround "地面" pos:[10,124] width:65 height:18 checked:false
    checkBox chkCollision "人体" pos:[82,124] width:65 height:18 checked:false
    dropdownList ddlLoop "" items:#("关闭循环", "收尾相同", "周期循环") pos:[155,121] width:85 selection:1

    fn copyFromMain =
    (
        pSoft.value=AutoBoneS_ToolValues[1]
        pGravity.value=AutoBoneS_ToolValues[2]
        pInertia.value=AutoBoneS_ToolValues[3]
        pDamping.value=AutoBoneS_ToolValues[4]
        pFollow.value=AutoBoneS_ToolValues[5]
        chkGround.checked=AutoBoneS_ToolValues[6]
        chkCollision.checked=AutoBoneS_ToolValues[7]
        ddlLoop.selection=AutoBoneS_ToolValues[8]
    )

    fn applyToMain =
    (
        AutoBoneS_ToolValues = #(pSoft.value, pGravity.value, pInertia.value, pDamping.value, pFollow.value, chkGround.checked, chkCollision.checked, ddlLoop.selection)
    )

    on AutoBoneS_SimpleParams open do (AutoBoneS_EnsureToolValues(); copyFromMain())
    on pSoft changed v do applyToMain()
    on pGravity changed v do applyToMain()
    on pInertia changed v do applyToMain()
    on pDamping changed v do applyToMain()
    on pFollow changed v do applyToMain()
    on chkGround changed v do applyToMain()
    on chkCollision changed v do applyToMain()
    on ddlLoop selected v do applyToMain()
)

rollout AutoBoneS_Toolbar_UI "" width:168 height:48
(
    button btnParams "参数" pos:[2,2] width:50 height:20 tooltip:"打开简化参数面板"
    button btnSolve "解算" pos:[54,2] width:50 height:20 tooltip:"直接应用当前参数并开始解算"
    button btnPose "选择集" pos:[106,2] width:60 height:20
    button btnAnim "工具" pos:[2,25] width:50 height:20
    button btnCollision "碰撞" pos:[54,25] width:50 height:20
    button btnMain "完整" pos:[106,25] width:60 height:20 tooltip:"关闭工具栏并显示完整界面"

    on btnParams pressed do AutoBoneS_OpenSimpleParams()
    on btnSolve pressed do
    (
        try(if AutoBoneS_SimpleParams != undefined do AutoBoneS_SimpleParams.applyToMain())catch()
        AutoBoneS_RunFromToolbar()
    )
    on btnPose pressed do AutoBoneS_OpenToolbarTool 1
    on btnAnim pressed do AutoBoneS_OpenToolbarTool 2
    on btnCollision pressed do AutoBoneS_OpenToolbarTool 3
    on btnMain pressed do AutoBoneS_ShowMainUI()
)

createDialog AutoBoneS_Toolbar_UI width:168 height:48 style:#()
try
(
    cui.registerDialogBar AutoBoneS_Toolbar_UI minSize:[168,48] maxSize:[168,48] style:#(#cui_dock_top,#cui_dock_bottom,#cui_floatable,#cui_handles)
    cui.dockDialogBar AutoBoneS_Toolbar_UI #cui_dock_top
)catch
(
    try(destroyDialog AutoBoneS_Toolbar_UI)catch()
    createDialog AutoBoneS_Toolbar_UI width:168 height:48 style:#(#style_titlebar,#style_sysmenu,#style_toolwindow)
)
