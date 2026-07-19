global AutoBoneS_PresetNameResult

try(destroyDialog AutoBoneS_SetPresetName_UI)catch()
rollout AutoBoneS_SetPresetName_UI "保存预设" width:260 height:92
(
    editText edtPresetName "名称" pos:[12,14] width:236 height:22 text:"Preset"
    button btnPresetOK "保存" pos:[52,54] width:72 height:25
    button btnPresetCancel "取消" pos:[136,54] width:72 height:25
    on btnPresetOK pressed do
    (
        AutoBoneS_PresetNameResult = edtPresetName.text
        destroyDialog AutoBoneS_SetPresetName_UI
    )
    on btnPresetCancel pressed do
    (
        AutoBoneS_PresetNameResult = undefined
        destroyDialog AutoBoneS_SetPresetName_UI
    )
)

try(cui.unRegisterDialogBar AutoBoneS_SelectSet_UI)catch()
try(destroyDialog AutoBoneS_SelectSet_UI)catch()
rollout AutoBoneS_SelectSet_UI "AutoBoneS 选择集 / Pose" width:300 height:234
(
    local rootPath = @"C:\Users\13037\Desktop\MAX-AutoBoneS"
    local dataMsPath = @"C:\Users\13037\Desktop\MAX-AutoBoneS\autobones_selection_set_names.ms"

    radioButtons rbPage "" labels:#("单 Pose", "动画") columns:2 pos:[8,5] width:284 height:20 default:1

    editText edtPoseName "" pos:[8,29] width:216 height:20 text:"AutoSet"
    button btnPoseSave "保存" pos:[228,28] width:64 height:22 tooltip:"保存当前明确选择对象的单帧 Pose。"
    listBox lstPose "" pos:[8,54] width:284 height:6
    button btnPoseSelect "选择" pos:[8,162] width:40 height:22 tooltip:"只选择集合中明确保存的对象。"
    button btnPoseWorld "世界" pos:[52,162] width:40 height:22 tooltip:"粘贴世界 Pose。"
    button btnPoseLocal "相对" pos:[96,162] width:40 height:22 tooltip:"粘贴相对父级 Pose。"
    checkbox chkPoseOnly "仅选择" pos:[140,165] width:62 height:18 checked:true tooltip:"只粘贴集合与场景当前选择的交集。"
    button btnPoseRefresh "刷新" pos:[206,162] width:40 height:22
    button btnPoseDelete "删除" pos:[250,162] width:40 height:22
    dropdownList ddlPosePreset "" pos:[8,188] width:156 items:#()
    button btnPosePresetSave "存" pos:[168,188] width:36 height:22
    button btnPosePresetLoad "载" pos:[208,188] width:36 height:22
    button btnPosePresetDelete "×" pos:[248,188] width:36 height:22

    editText edtAnimName "" pos:[8,29] width:216 height:20 text:"Animation" visible:false
    button btnAnimSave "保存" pos:[228,28] width:64 height:22 visible:false tooltip:"按下方范围和采样模式保存动画集合。"
    button btnAnimRange "场景" pos:[8,54] width:56 height:22 visible:false tooltip:"切换保存范围：场景或自定义。"
    button btnAnimSample "关键帧" pos:[68,54] width:64 height:22 visible:false tooltip:"切换逐帧或关键帧采样。"
    checkbox chkShared "共享帧" pos:[136,57] width:60 height:18 checked:true enabled:true visible:false tooltip:"关键帧模式使用合并后的关键帧时间。"
    button btnAnimTime "原帧" pos:[200,54] width:88 height:22 visible:false tooltip:"切换原帧或当前帧粘贴。"
    spinner spStart "" pos:[8,80] width:66 height:20 range:[-100000,100000,0] type:#integer enabled:false visible:false
    label lblAnimTo "to" pos:[78,83] width:14 height:16 visible:false
    spinner spEnd "" pos:[96,80] width:66 height:20 range:[-100000,100000,100] type:#integer enabled:false visible:false
    checkbox chkPastePos "位移" pos:[168,83] width:38 height:18 checked:true visible:false tooltip:"粘贴位移通道。"
    checkbox chkPasteRot "旋转" pos:[208,83] width:38 height:18 checked:true visible:false tooltip:"粘贴旋转通道。"
    checkbox chkPasteScale "缩放" pos:[248,83] width:38 height:18 checked:true visible:false tooltip:"粘贴缩放通道。"
    listBox lstAnim "" pos:[8,104] width:284 height:6 visible:false
    button btnAnimSelect "选择" pos:[8,212] width:40 height:22 visible:false tooltip:"只选择动画集合中明确保存的对象。"
    checkbutton btnAnimWorld "世界" pos:[52,212] width:40 height:22 visible:false checked:true highlightColor:(color 70 145 220) tooltip:"按世界变换粘贴。"
    checkbutton btnAnimLocal "相对" pos:[96,212] width:40 height:22 visible:false checked:true highlightColor:(color 220 135 55) tooltip:"按直接父级姿态粘贴。"
    checkbox chkAnimOnly "仅选择" pos:[140,215] width:62 height:18 checked:false visible:false tooltip:"只粘贴集合与当前选择的交集。"
    button btnAnimRefresh "刷新" pos:[206,212] width:40 height:22 visible:false
    button btnAnimDelete "删除" pos:[250,212] width:40 height:22 visible:false
    dropdownList ddlAnimPreset "" pos:[8,238] width:156 items:#() visible:false
    button btnAnimPresetSave "存" pos:[168,238] width:36 height:22 visible:false
    button btnAnimPresetLoad "载" pos:[208,238] width:36 height:22 visible:false
    button btnAnimPresetDelete "×" pos:[248,238] width:36 height:22 visible:false
    label lblStatus "就绪" pos:[8,264] width:284 height:16
    timer tmrStatus interval:250 active:true
    radioButtons rbRange "" labels:#("场景","自定义") columns:2 visible:false
    radioButtons rbSample "" labels:#("逐帧","关键帧") columns:2 default:2 visible:false
    radioButtons rbTime "" labels:#("原帧","当前帧") columns:2 visible:false
    fn pyString s =
    (
        local t = substituteString (s as string) "\\" "\\\\"
        t = substituteString t "\"" "\\\""
        "\"" + t + "\""
    )
    fn pyBool value = if value then "True" else "False"
    fn loadTool = python.Execute ("import sys; p=" + pyString rootPath + "; sys.path.insert(0,p) if p not in sys.path else None; sys.modules.pop('autobones_selection_set_tool',None); import autobones_selection_set_tool as t")
    fn poseName = if lstPose.selection > 0 then lstPose.selected else ""
    fn animName = if lstAnim.selection > 0 then lstAnim.selected else ""
    fn posePresetName = if ddlPosePreset.selection > 0 then ddlPosePreset.selected else ""
    fn animPresetName = if ddlAnimPreset.selection > 0 then ddlAnimPreset.selected else ""

    fn refreshData =
    (
        global AutoBoneS_SelectSetNames
        global AutoBoneS_PosePresetNames
        global AutoBoneS_AnimationSetNames
        global AutoBoneS_AnimationPresetNames
        global AutoBoneS_AnimationRangeStart
        global AutoBoneS_AnimationRangeEnd
        loadTool()
        python.Execute ("import autobones_selection_set_tool as t; t.write_ui_data_ms(" + pyString dataMsPath + ")")
        if doesFileExist dataMsPath do fileIn dataMsPath quiet:true
        lstPose.items = if AutoBoneS_SelectSetNames == undefined then #() else AutoBoneS_SelectSetNames
        ddlPosePreset.items = if AutoBoneS_PosePresetNames == undefined then #() else AutoBoneS_PosePresetNames
        lstAnim.items = if AutoBoneS_AnimationSetNames == undefined then #() else AutoBoneS_AnimationSetNames
        ddlAnimPreset.items = if AutoBoneS_AnimationPresetNames == undefined then #() else AutoBoneS_AnimationPresetNames
        if rbRange.state == 1 then
        (
            if AutoBoneS_AnimationRangeStart != undefined do spStart.value = AutoBoneS_AnimationRangeStart
            if AutoBoneS_AnimationRangeEnd != undefined do spEnd.value = AutoBoneS_AnimationRangeEnd
        )
    )

    fn setPoseVisible value =
    (
        for control in #(edtPoseName,btnPoseSave,lstPose,btnPoseRefresh,btnPoseSelect,chkPoseOnly,btnPoseWorld,btnPoseLocal,btnPoseDelete,ddlPosePreset,btnPosePresetSave,btnPosePresetLoad,btnPosePresetDelete) do control.visible = value
    )
    fn setAnimVisible value =
    (
        for control in #(edtAnimName,btnAnimSave,btnAnimRange,btnAnimSample,chkShared,btnAnimTime,spStart,lblAnimTo,spEnd,chkPastePos,chkPasteRot,chkPasteScale,lstAnim,btnAnimRefresh,btnAnimSelect,chkAnimOnly,btnAnimWorld,btnAnimLocal,btnAnimDelete,ddlAnimPreset,btnAnimPresetSave,btnAnimPresetLoad,btnAnimPresetDelete) do control.visible = value
    )
    fn updatePage =
    (
        local posePage = rbPage.state == 1
        setPoseVisible posePage
        setAnimVisible (not posePage)
        lblStatus.visible = true
        lblStatus.pos = if posePage then [8,214] else [8,264]
        local targetHeight = if posePage then 280 else 360
        try(setDialogSize AutoBoneS_SelectSet_UI [300,targetHeight])catch()
    )
    fn askPresetName =
    (
        AutoBoneS_PresetNameResult = undefined
        createDialog AutoBoneS_SetPresetName_UI modal:true
        AutoBoneS_PresetNameResult
    )
    fn requireName value kind =
    (
        if value == "" then
        (
            messageBox ("请先选择" + kind + "。") title:"AutoBoneS"
            false
        ) else true
    )
    fn updateAnimButtons =
    (
        btnAnimRange.text = if rbRange.state == 1 then "场景" else "自定义"
        btnAnimSample.text = if rbSample.state == 1 then "逐帧" else "关键帧"
        btnAnimTime.text = if rbTime.state == 1 then "原帧" else "当前帧"
    )
    fn animSampleMode = if rbSample.state == 1 then "every_frame" else if chkShared.checked then "shared_keys" else "per_node_keys"
    fn animChannelsValid = chkPastePos.checked or chkPasteRot.checked or chkPasteScale.checked
    fn animChannelArgs = "," + pyBool chkPastePos.checked + "," + pyBool chkPasteRot.checked + "," + pyBool chkPasteScale.checked
    fn animTimeMode = if rbTime.state == 1 then "original" else "current"

    on tmrStatus tick do
    (
        local value = ""
        try(value = getUserProp rootNode "AutoBoneS_Status")catch()
        if value != undefined and value != "" do lblStatus.text = value
    )
    on AutoBoneS_SelectSet_UI open do (chkShared.enabled = rbSample.state == 2; refreshData(); updateAnimButtons(); updatePage())
    on rbPage changed state do updatePage()
    on rbRange changed state do
    (
        spStart.enabled = state == 2
        spEnd.enabled = state == 2
        if state == 1 do refreshData()
    )
    on rbSample changed state do chkShared.enabled = state == 2
    on btnAnimRange pressed do (rbRange.state = if rbRange.state == 1 then 2 else 1; spStart.enabled = rbRange.state == 2; spEnd.enabled = rbRange.state == 2; if rbRange.state == 1 do refreshData(); updateAnimButtons())
    on btnAnimSample pressed do (rbSample.state = if rbSample.state == 1 then 2 else 1; chkShared.enabled = rbSample.state == 2; updateAnimButtons())
    on btnAnimTime pressed do (rbTime.state = if rbTime.state == 1 then 2 else 1; updateAnimButtons())
    on btnAnimWorld changed state do if not state do (btnAnimWorld.checked = true; if requireName (animName()) "动画集合" do if animChannelsValid() then (loadTool(); python.Execute ("t.paste_animation_world(" + pyString (animName()) + "," + pyString (animTimeMode()) + "," + pyBool chkAnimOnly.checked + animChannelArgs() + ")")) else messageBox "请至少选择一个粘贴通道。" title:"AutoBoneS")
    on btnAnimLocal changed state do if not state do (btnAnimLocal.checked = true; if requireName (animName()) "动画集合" do if animChannelsValid() then (loadTool(); python.Execute ("t.paste_animation_local(" + pyString (animName()) + "," + pyString (animTimeMode()) + "," + pyBool chkAnimOnly.checked + animChannelArgs() + ")")) else messageBox "请至少选择一个粘贴通道。" title:"AutoBoneS")

    on btnAnimRefresh pressed do refreshData()
    on btnPoseSave pressed do (loadTool(); python.Execute ("t.save(" + pyString edtPoseName.text + ")"); refreshData())
    on btnPoseSelect pressed do if requireName (poseName()) "Pose 集合" do (loadTool(); python.Execute ("t.select_nodes(" + pyString (poseName()) + ")"))
    on btnPoseWorld pressed do if requireName (poseName()) "Pose 集合" do (loadTool(); python.Execute ("t.paste_world(" + pyString (poseName()) + "," + pyBool chkPoseOnly.checked + ")"))
    on btnPoseLocal pressed do if requireName (poseName()) "Pose 集合" do (loadTool(); python.Execute ("t.paste_local(" + pyString (poseName()) + "," + pyBool chkPoseOnly.checked + ")"))
    on btnPoseDelete pressed do if requireName (poseName()) "Pose 集合" do if queryBox "确定删除选中的 Pose 集合？" title:"AutoBoneS" do (loadTool(); python.Execute ("t.delete(" + pyString (poseName()) + ")"); refreshData())

    on btnPosePresetSave pressed do
    (
        local n = askPresetName()
        if n != undefined and n != "" do (loadTool(); python.Execute ("t.save_pose_preset(" + pyString n + ")"); refreshData())
    )
    on btnPosePresetLoad pressed do if requireName (posePresetName()) "Pose 预设" do if queryBox "加载会替换当前所有 Pose 集合，继续？" title:"AutoBoneS" do (loadTool(); python.Execute ("t.load_pose_preset(" + pyString (posePresetName()) + ")"); refreshData())
    on btnPosePresetDelete pressed do if requireName (posePresetName()) "Pose 预设" do if queryBox "确定删除选中的 Pose 预设？" title:"AutoBoneS" do (loadTool(); python.Execute ("t.delete_pose_preset(" + pyString (posePresetName()) + ")"); refreshData())

    on btnAnimSave pressed do
    (
        loadTool()
        python.Execute ("t.save_animation(" + pyString edtAnimName.text + "," + (spStart.value as string) + "," + (spEnd.value as string) + "," + pyString (animSampleMode()) + "," + pyBool (rbRange.state == 1) + ")")
        refreshData()
    )
    on btnAnimSelect pressed do if requireName (animName()) "动画集合" do (loadTool(); python.Execute ("t.select_animation_nodes(" + pyString (animName()) + ")"))
    on btnAnimDelete pressed do if requireName (animName()) "动画集合" do if queryBox "确定删除选中的动画集合？" title:"AutoBoneS" do (loadTool(); python.Execute ("t.delete_animation(" + pyString (animName()) + ")"); refreshData())

    on btnAnimPresetSave pressed do
    (
        local n = askPresetName()
        if n != undefined and n != "" do (loadTool(); python.Execute ("t.save_animation_preset(" + pyString n + ")"); refreshData())
    )
    on btnAnimPresetLoad pressed do if requireName (animPresetName()) "动画预设" do if queryBox "加载会替换当前所有动画集合，继续？" title:"AutoBoneS" do (loadTool(); python.Execute ("t.load_animation_preset(" + pyString (animPresetName()) + ")"); refreshData())
    on btnAnimPresetDelete pressed do if requireName (animPresetName()) "动画预设" do if queryBox "确定删除选中的动画预设？" title:"AutoBoneS" do (loadTool(); python.Execute ("t.delete_animation_preset(" + pyString (animPresetName()) + ")"); refreshData())
)

fn AutoBoneS_GetSecondaryPos windowWidth windowHeight =
(
    local managedPos=undefined
    try(managedPos=AutoBoneS_GetAvailableToolPos windowWidth windowHeight)catch()
    if managedPos != undefined then return managedPos
    local result = undefined
    try
    (
        local mainPos = getDialogPos AutoBoneS_UI
        local mainSize = getDialogSize AutoBoneS_UI
        local maxPos = getMAXWindowPos()
        local maxSize = getMAXWindowSize()
        local gap = 6
        local x = if (mainPos.x + mainSize.x / 2) <= (maxPos.x + maxSize.x / 2) then mainPos.x + mainSize.x + gap else mainPos.x - windowWidth - gap
        local y = mainPos.y
        x = amax maxPos.x (amin (maxPos.x + maxSize.x - windowWidth) x)
        y = amax maxPos.y (amin (maxPos.y + maxSize.y - windowHeight) y)
        result = [x,y]
    )
    catch()
    result
)

AutoBoneS_SecondaryPos = AutoBoneS_GetSecondaryPos 300 360
try
(
    if AutoBoneS_SecondaryPos == undefined then createDialog AutoBoneS_SelectSet_UI width:300 height:360 style:#(#style_toolwindow,#style_sysmenu,#style_resizing)
    else createDialog AutoBoneS_SelectSet_UI pos:AutoBoneS_SecondaryPos width:300 height:360 style:#(#style_toolwindow,#style_sysmenu,#style_resizing)
    cui.registerDialogBar AutoBoneS_SelectSet_UI minSize:[300,234] maxSize:[300,360] style:#(#cui_dock_left,#cui_dock_right,#cui_floatable,#cui_handles)
)
catch
(
    try(destroyDialog AutoBoneS_SelectSet_UI)catch()
    if AutoBoneS_SecondaryPos == undefined then createDialog AutoBoneS_SelectSet_UI width:300 height:360 style:#(#style_toolwindow,#style_sysmenu)
    else createDialog AutoBoneS_SelectSet_UI pos:AutoBoneS_SecondaryPos width:300 height:360 style:#(#style_toolwindow,#style_sysmenu)
)