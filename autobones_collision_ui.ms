global AutoBoneS_PresetNameResult
try(destroyDialog AutoBoneS_PresetName_UI)catch()

rollout AutoBoneS_PresetName_UI "保存预设" width:260 height:92
(
    editText edtPresetName "名称" pos:[12,14] width:236 height:22 text:""
    button btnPresetNameOK "保存" pos:[82,52] width:76 height:26
    button btnPresetNameCancel "取消" pos:[166,52] width:76 height:26

    on AutoBoneS_PresetName_UI open do setFocus edtPresetName

    on btnPresetNameOK pressed do
    (
        if edtPresetName.text == "" then
            messageBox "预设名称不能为空。" title:"AutoBoneS"
        else
        (
            AutoBoneS_PresetNameResult = edtPresetName.text
            destroyDialog AutoBoneS_PresetName_UI
        )
    )

    on btnPresetNameCancel pressed do
    (
        AutoBoneS_PresetNameResult = undefined
        destroyDialog AutoBoneS_PresetName_UI
    )
)

try(cui.unRegisterDialogBar AutoBoneS_Collision_UI)catch()
try(destroyDialog AutoBoneS_Collision_UI)catch()

rollout AutoBoneS_Collision_UI "AutoBoneS 碰撞设置" width:300 height:280
(
    local rootPath = @"C:\Users\13037\Desktop\MAX-AutoBoneS"
    local namesMsPath = @"C:\Users\13037\Desktop\MAX-AutoBoneS\autobones_collision_names.ms"
    local presetsMsPath = @"C:\Users\13037\Desktop\MAX-AutoBoneS\autobones_collision_presets.ms"
    local settingsMsPath = @"C:\Users\13037\Desktop\MAX-AutoBoneS\autobones_collision_settings.ms"
    local loadingCollisionSettings = false

    radioButtons rbPage "" labels:#("人体胶囊", "飘带范围") columns:2 pos:[8,5] width:284 height:20 default:1

    groupBox grpBody "" pos:[4,25] width:292 height:249
    label lblName "" pos:[8,34] width:1 height:1
    editText edtName "" pos:[8,33] width:284 height:20 text:"Capsule" tooltip:"新碰撞体名称。"
    label lblBodyRadius "身体" pos:[8,61] width:32 height:16
    spinner spBodyRadius "" pos:[42,58] width:64 height:20 range:[0.01,100000,3.0] type:#float scale:0.5
    label lblLimbRadius "四肢" pos:[112,61] width:32 height:16
    spinner spLimbRadius "" pos:[146,58] width:64 height:20 range:[0.01,100000,1.0] type:#float scale:0.5
    button btnShowAll "显示" pos:[216,58] width:36 height:20
    button btnHideAll "隐藏" pos:[256,58] width:36 height:20

    button btnAdd "选择添加" pos:[8,82] width:70 height:22 tooltip:"选择两个节点作为胶囊两端。"
    button btnAutoBody "自动身体" pos:[82,82] width:70 height:22 tooltip:"选择 Biped 对象自动生成身体胶囊。"
    dropdownList ddlPreset "" pos:[156,82] width:68 items:#()
    button btnSavePreset "存" pos:[228,82] width:20 height:22
    button btnLoadPreset "载" pos:[250,82] width:20 height:22
    button btnDeletePreset "×" pos:[272,82] width:20 height:22 tooltip:"删除预设"

    listBox lstColliders "" pos:[8,106] width:284 height:6
    dotNetControl lblDisabled "System.Windows.Forms.Label" pos:[8,174] width:284 height:16

    button btnToggle "启停" pos:[8,194] width:38 height:22 tooltip:"切换当前碰撞体启用状态。"
    button btnDelete "删除" pos:[50,194] width:38 height:22
    button btnClearAll "清空" pos:[92,194] width:38 height:22 tooltip:"删除全部人体碰撞体。"
    button btnVisual "更新选中" pos:[134,194] width:66 height:22
    button btnVisualAll "更新全部" pos:[204,194] width:66 height:22

    checkbutton btnJointExpand "关节点调整 ▼" pos:[8,220] width:284 height:22 checked:false
    button btnJointRadius "设半径" pos:[8,246] width:52 height:22 visible:false
    spinner spJointRadius "" pos:[64,246] width:58 height:20 range:[0.01,100000,1.0] type:#float scale:0.05 visible:false tooltip:"绝对半径。"
    spinner spJointRadiusStep "" pos:[126,246] width:58 height:20 range:[0.01,100000,0.10] type:#float scale:0.05 visible:false tooltip:"增减步长。"
    button btnJointRadiusPlus "+" pos:[188,246] width:24 height:22 visible:false
    button btnJointRadiusMinus "-" pos:[216,246] width:24 height:22 visible:false
    checkbutton btnJointEdit "编辑位置" pos:[244,246] width:48 height:22 checked:false visible:false

    groupBox grpRibbon "" pos:[4,25] width:292 height:130
    label lblRibbonThickness "厚度" pos:[8,37] width:34 height:16
    spinner spRibbonThickness "" pos:[44,34] width:64 height:20 range:[0,10000,0.5] type:#float scale:0.1
    label lblRibbonHalfWidth "半宽" pos:[114,37] width:34 height:16
    spinner spRibbonHalfWidth "" pos:[150,34] width:64 height:20 range:[0,100000,0.0] type:#float scale:0.5

    label lblRibbonSamples "采样" pos:[8,63] width:34 height:16
    spinner spRibbonSamples "" pos:[44,60] width:64 height:20 range:[1,9,3] type:#integer scale:1
    label lblRibbonAxis "轴向" pos:[114,63] width:34 height:16
    dropdownList ddlRibbonAxis "" pos:[150,60] width:64 items:#("自动", "局部X", "局部Y", "局部Z") selection:1
    label lblCollisionIterations "迭代" pos:[220,63] width:34 height:16
    spinner spCollisionIterations "" pos:[256,60] width:36 height:20 range:[1,4,2] type:#integer scale:1

    button btnPreviewRibbon "预览" pos:[8,86] width:138 height:24
    button btnClearRibbon "清除" pos:[154,86] width:138 height:24

    fn pyString s =
    (
        local t = s as string
        t = substituteString t "\\" "\\\\"
        t = substituteString t "\"" "\\\""
        "\"" + t + "\""
    )

    fn ribbonAxisValue =
    (
        ddlRibbonAxis.selection - 1
    )

    fn setBodyVisible v =
    (
        grpBody.visible = v
        lblName.visible = v
        edtName.visible = v
        lblBodyRadius.visible = v
        spBodyRadius.visible = v
        lblLimbRadius.visible = v
        spLimbRadius.visible = v
        btnAdd.visible = v
        btnAutoBody.visible = v
        btnShowAll.visible = v
        btnHideAll.visible = v
        ddlPreset.visible = v
        btnSavePreset.visible = v
        btnLoadPreset.visible = v
        btnDeletePreset.visible = v
        btnJointExpand.visible = v
        spJointRadius.visible = v and btnJointExpand.checked
        btnJointRadius.visible = v and btnJointExpand.checked
        btnJointEdit.visible = v and btnJointExpand.checked
        btnJointRadiusMinus.visible = v and btnJointExpand.checked
        spJointRadiusStep.visible = v and btnJointExpand.checked
        btnJointRadiusPlus.visible = v and btnJointExpand.checked
        lstColliders.visible = v
        btnToggle.visible = v
        if not v do lblDisabled.visible = false
        btnDelete.visible = v
        btnClearAll.visible = v
        btnVisual.visible = v
        btnVisualAll.visible = v
    )

    fn setRibbonVisible v =
    (
        grpRibbon.visible = v
        lblRibbonThickness.visible = v
        spRibbonThickness.visible = v
        lblRibbonHalfWidth.visible = v
        spRibbonHalfWidth.visible = v
        lblRibbonSamples.visible = v
        spRibbonSamples.visible = v
        lblRibbonAxis.visible = v
        ddlRibbonAxis.visible = v
        lblCollisionIterations.visible = v
        spCollisionIterations.visible = v
        btnPreviewRibbon.visible = v
        btnClearRibbon.visible = v
    )

    fn layoutCollisionWindow = ()

    fn updatePage =
    (
        setBodyVisible (rbPage.state == 1)
        setRibbonVisible (rbPage.state == 2)
        layoutCollisionWindow()
    )

    fn loadTool =
    (
        python.Execute ("import sys; p=" + pyString rootPath + "; sys.path.insert(0, p) if p not in sys.path else None; sys.modules.pop('autobones_collision_tool', None); sys.modules.pop('autobones.collision_sets', None); import autobones_collision_tool as t")
    )

    fn selectedName =
    (
        global AutoBoneS_CollisionColliderNames
        if lstColliders.selection > 0 and AutoBoneS_CollisionColliderNames != undefined and lstColliders.selection <= AutoBoneS_CollisionColliderNames.count then AutoBoneS_CollisionColliderNames[lstColliders.selection] else ""
    )

    fn ribbonCallPrefix =
    (
        "import autobones_collision_tool as t; t.set_ribbon(" + (spRibbonThickness.value as string) + ", " + (spRibbonHalfWidth.value as string) + ", " + (spRibbonSamples.value as string) + ", " + (ribbonAxisValue() as string) + ", " + (spCollisionIterations.value as string) + "); "
    )

    fn refreshList =
    (
        global AutoBoneS_CollisionColliderNames
        global AutoBoneS_CollisionColliderLabels
        loadTool()
        python.Execute ("import autobones_collision_tool as t; t.write_names_ms(" + pyString namesMsPath + ")")
        if doesFileExist namesMsPath do fileIn namesMsPath quiet:true
        if AutoBoneS_CollisionColliderLabels == undefined then lstColliders.items=#() else lstColliders.items=AutoBoneS_CollisionColliderLabels
        lstColliders.selection = 0
        lblDisabled.visible = false
    )

    fn loadCollisionSettings =
    (
        global AutoBoneS_CollisionSettings
        loadTool()
        python.Execute ("import autobones_collision_tool as t; t.write_collision_settings_ms(" + pyString settingsMsPath + ")")
        if doesFileExist settingsMsPath do fileIn settingsMsPath quiet:true
        if AutoBoneS_CollisionSettings != undefined and AutoBoneS_CollisionSettings.count >= 5 do
        (
            loadingCollisionSettings = true
            spRibbonThickness.value = AutoBoneS_CollisionSettings[1]
            spRibbonHalfWidth.value = AutoBoneS_CollisionSettings[2]
            spRibbonSamples.value = AutoBoneS_CollisionSettings[3]
            ddlRibbonAxis.selection = AutoBoneS_CollisionSettings[4] + 1
            spCollisionIterations.value = AutoBoneS_CollisionSettings[5]
            loadingCollisionSettings = false
        )
    )

    fn refreshPresetList =
    (
        global AutoBoneS_CollisionPresetNames
        loadTool()
        python.Execute ("import autobones_collision_tool as t; t.write_preset_names_ms(" + pyString presetsMsPath + ")")
        if doesFileExist presetsMsPath do fileIn presetsMsPath quiet:true
        if AutoBoneS_CollisionPresetNames == undefined then ddlPreset.items=#() else ddlPreset.items=AutoBoneS_CollisionPresetNames
        if ddlPreset.items.count > 0 do
        (
            ddlPreset.selection = 1
        )
    )

    on AutoBoneS_Collision_UI open do
    (
        lblDisabled.Text = "已停用：此碰撞体不参与解算"
        lblDisabled.TextAlign = (dotNetClass "System.Drawing.ContentAlignment").MiddleCenter
        lblDisabled.BackColor = (dotNetClass "System.Drawing.Color").Firebrick
        lblDisabled.ForeColor = (dotNetClass "System.Drawing.Color").White
        lblDisabled.visible = false
        updatePage()
        loadCollisionSettings()
        refreshList()
        refreshPresetList()
    )

    on rbPage changed state do updatePage()

    on spRibbonThickness changed value do
    (
        if not loadingCollisionSettings do
        (
            loadTool()
            python.Execute (ribbonCallPrefix())
        )
    )

    on spRibbonHalfWidth changed value do
    (
        if not loadingCollisionSettings do
        (
            loadTool()
            python.Execute (ribbonCallPrefix())
        )
    )

    on spRibbonSamples changed value do
    (
        if not loadingCollisionSettings do
        (
            loadTool()
            python.Execute (ribbonCallPrefix())
        )
    )

    on ddlRibbonAxis selected index do
    (
        if not loadingCollisionSettings do
        (
            loadTool()
            python.Execute (ribbonCallPrefix())
        )
    )

    on spCollisionIterations changed value do
    (
        if not loadingCollisionSettings do
        (
            loadTool()
            python.Execute (ribbonCallPrefix())
        )
    )

    on btnJointExpand changed state do
    (
        btnJointExpand.text = if state then "关节点局部调整 ▲" else "关节点局部调整 ▼"
        updatePage()
    )

    on btnAdd pressed do
    (
        loadTool()
        python.Execute (ribbonCallPrefix() + "t.add_capsule(" + pyString edtName.text + ", " + (spBodyRadius.value as string) + ")")
        refreshList()
    )

    on btnAutoBody pressed do
    (
        loadTool()
        python.Execute (ribbonCallPrefix() + "t.auto_body(" + (spBodyRadius.value as string) + ", " + (spLimbRadius.value as string) + ", False); t.update_visuals()")
        refreshList()
    )

    on btnShowAll pressed do
    (
        loadTool()
        python.Execute "import autobones_collision_tool as t; t.show_visuals()"
    )

    on btnHideAll pressed do
    (
        loadTool()
        python.Execute "import autobones_collision_tool as t; t.hide_visuals()"
    )

    on btnSavePreset pressed do
    (
        AutoBoneS_PresetNameResult = undefined
        createDialog AutoBoneS_PresetName_UI modal:true
        local presetName = AutoBoneS_PresetNameResult
        if presetName != undefined and presetName != "" do
        (
            loadTool()
            python.Execute ("import autobones_collision_tool as t; t.save_body_preset(" + pyString presetName + ")")
            refreshPresetList()
            local idx = findItem ddlPreset.items presetName
            if idx > 0 do ddlPreset.selection = idx
        )
    )

    on btnLoadPreset pressed do
    (
        if ddlPreset.selection == 0 then messageBox "请先选择预设。" title:"AutoBoneS" else
        (
            loadTool()
            python.Execute ("import autobones_collision_tool as t; t.load_body_preset(" + pyString ddlPreset.selected + ")")
            refreshList()
        )
    )

    on btnDeletePreset pressed do
    (
        if ddlPreset.selection == 0 then messageBox "请先选择预设。" title:"AutoBoneS" else
        (
            local presetName = ddlPreset.selected
            if queryBox ("确定删除预设 " + presetName + "？") title:"AutoBoneS" do
            (
                loadTool()
                python.Execute ("import autobones_collision_tool as t; t.delete_body_preset(" + pyString presetName + ")")
                refreshPresetList()
            )
        )
    )

    on btnJointRadius pressed do
    (
        loadTool()
        python.Execute ("import autobones_collision_tool as t; t.set_selected_joint_radius(" + (spJointRadius.value as string) + ")")
        refreshList()
    )

    on btnJointRadiusMinus pressed do
    (
        loadTool()
        python.Execute ("import autobones_collision_tool as t; t.adjust_selected_joint_radius(-" + (spJointRadiusStep.value as string) + ")")
        refreshList()
    )

    on btnJointRadiusPlus pressed do
    (
        loadTool()
        python.Execute ("import autobones_collision_tool as t; t.adjust_selected_joint_radius(" + (spJointRadiusStep.value as string) + ")")
        refreshList()
    )

    on btnJointEdit changed state do
    (
        loadTool()
        if state then
        (
            btnJointEdit.text = "保存位置"
            python.Execute "import autobones_collision_tool as t; t.begin_joint_edit()"
        )
        else
        (
            btnJointEdit.text = "编辑位置"
            python.Execute "import autobones_collision_tool as t; t.end_joint_edit()"
        )
    )

    on btnPreviewRibbon pressed do
    (
        loadTool()
        python.Execute (ribbonCallPrefix() + "t.preview_ribbon(" + (spRibbonThickness.value as string) + ", " + (spRibbonHalfWidth.value as string) + ", " + (spRibbonSamples.value as string) + ", " + (ribbonAxisValue() as string) + ")")
    )

    on btnClearRibbon pressed do
    (
        loadTool()
        python.Execute "import autobones_collision_tool as t; t.clear_ribbon_preview()"
    )

    on btnClearAll pressed do
    (
        if queryBox "确定删除所有人体碰撞体和可视化？" title:"AutoBoneS" do
        (
            loadTool()
            python.Execute "import autobones_collision_tool as t; t.clear_all()"
            refreshList()
        )
    )

    on lstColliders selected index do
    (
        lblDisabled.visible = rbPage.state == 1 and index > 0 and (findString lstColliders.selected "[OFF] ") == 1
    )

    on btnToggle pressed do
    (
        local n = selectedName()
        if n != "" then
        (
            loadTool()
            python.Execute ("import autobones_collision_tool as t; t.toggle_enabled(" + pyString n + ")")
            refreshList()
        )
        else if selection.count > 0 then
        (
            loadTool()
            python.Execute "import autobones_collision_tool as t; t.toggle_selected_enabled()"
            refreshList()
        )
        else
            messageBox "请在列表中选择碰撞体，或在3ds Max场景中选择一个或多个骨骼对象。" title:"AutoBoneS"
    )

    on btnDelete pressed do
    (
        local n = selectedName()
        if n == "" then messageBox "请先选择一个碰撞体。" title:"AutoBoneS" else
        (
            loadTool()
            python.Execute ("import autobones_collision_tool as t; t.delete(" + pyString n + ")")
            refreshList()
        )
    )

    on btnVisual pressed do
    (
        local n = selectedName()
        if n == "" then messageBox "请先选择一个碰撞体。" title:"AutoBoneS" else
        (
            loadTool()
            python.Execute (ribbonCallPrefix() + "t.set_radii(" + (spBodyRadius.value as string) + ", " + (spLimbRadius.value as string) + ", " + pyString n + "); t.update_visuals()")
        )
    )

    on btnVisualAll pressed do
    (
        loadTool()
        python.Execute (ribbonCallPrefix() + "t.set_radii(" + (spBodyRadius.value as string) + ", " + (spLimbRadius.value as string) + "); t.update_visuals()")
    )
)

fn AutoBoneS_GetCollisionPos windowWidth windowHeight =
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

AutoBoneS_CollisionPos = AutoBoneS_GetCollisionPos 300 280
try
(
    if AutoBoneS_CollisionPos == undefined then createDialog AutoBoneS_Collision_UI width:300 height:280 style:#(#style_toolwindow,#style_sysmenu,#style_resizing)
    else createDialog AutoBoneS_Collision_UI pos:AutoBoneS_CollisionPos width:300 height:280 style:#(#style_toolwindow,#style_sysmenu,#style_resizing)
    cui.registerDialogBar AutoBoneS_Collision_UI minSize:[300,280] maxSize:[300,280] style:#(#cui_dock_left,#cui_dock_right,#cui_floatable,#cui_handles)
)
catch
(
    try(destroyDialog AutoBoneS_Collision_UI)catch()
    if AutoBoneS_CollisionPos == undefined then createDialog AutoBoneS_Collision_UI width:300 height:280 style:#(#style_toolwindow,#style_sysmenu)
    else createDialog AutoBoneS_Collision_UI pos:AutoBoneS_CollisionPos width:300 height:280 style:#(#style_toolwindow,#style_sysmenu)
)