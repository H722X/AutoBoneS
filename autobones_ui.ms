try(destroyDialog AutoBoneS_UI)catch()

fn AutoBoneS_RectanglesOverlap a b =
(
    not (a[1]+a[3] <= b[1] or b[1]+b[3] <= a[1] or a[2]+a[4] <= b[2] or b[2]+b[4] <= a[2])
)

fn AutoBoneS_AppendWindowRect rolloutValue result =
(
    try
    (
        local p=getDialogPos rolloutValue
        local s=getDialogSize rolloutValue
        if s.x > 0 and s.y > 0 do append result #(p.x,p.y,s.x,s.y)
    )catch()
    result
)

fn AutoBoneS_OpenToolRects =
(
    local result=#()
    try(AutoBoneS_AppendWindowRect AutoBoneS_SelectSet_UI result)catch()
    try(AutoBoneS_AppendWindowRect AutoBoneS_AnimationTools_UI result)catch()
    try(AutoBoneS_AppendWindowRect AutoBoneS_Collision_UI result)catch()
    result
)

fn AutoBoneS_GetAvailableToolPos windowWidth windowHeight =
(
    local result=undefined
    try
    (
        local mainPos=getDialogPos AutoBoneS_UI
        local mainSize=getDialogSize AutoBoneS_UI
        local maxPos=getMAXWindowPos()
        local maxSize=getMAXWindowSize()
        local gap=6
        local direction=if (mainPos.x+mainSize.x/2) <= (maxPos.x+maxSize.x/2) then 1 else -1
        local firstX=if direction == 1 then mainPos.x+mainSize.x+gap else mainPos.x-windowWidth-gap
        local obstacles=AutoBoneS_OpenToolRects()
        local maxRight=maxPos.x+maxSize.x
        local maxBottom=maxPos.y+maxSize.y
        local found=false
        for column=0 to 12 while not found do
        (
            local x=firstX+direction*column*(windowWidth+gap)
            if x >= maxPos.x and x+windowWidth <= maxRight do
            (
                local y=amax maxPos.y mainPos.y
                local searching=true
                while searching and y+windowHeight <= maxBottom do
                (
                    local candidate=#(x,y,windowWidth,windowHeight)
                    local collision=undefined
                    for obstacle in obstacles do
                    (
                        if collision == undefined and AutoBoneS_RectanglesOverlap candidate obstacle do collision=obstacle
                    )
                    if collision == undefined then
                    (
                        result=[x,y]
                        found=true
                        searching=false
                    )
                    else y=collision[2]+collision[4]+gap
                )
            )
        )
        if not found do
        (
            local fallbackX=amax maxPos.x (amin (maxRight-windowWidth) firstX)
            local fallbackY=amax maxPos.y (amin (maxBottom-windowHeight) mainPos.y)
            result=[fallbackX,fallbackY]
        )
    )catch()
    result
)

rollout AutoBoneS_UI "AutoBoneS 飘带效果调试" width:330 height:640
(
    label lblInfo "先选中骨链根骨，调参数后点击：写入参数并测试" pos:[10,10] width:310 height:18

    groupBox grpPreset "效果预设" pos:[10,35] width:310 height:58
    button btnSoft "软布" pos:[18,58] width:54 height:24 tooltip:"轻柔、松散、布料感强，适合软布条。"
    button btnHeavy "重布" pos:[78,58] width:54 height:24 tooltip:"更重、更稳、收敛更快，适合厚布/重布。"
    button btnRibbon "飘带" pos:[138,58] width:54 height:24 tooltip:"通用飘带预设，甩动、跟随、柔软度较均衡。"
    button btnRope "绳子" pos:[198,58] width:54 height:24 tooltip:"更硬、更整体，适合绳子或硬带。"
    button btnTail "尾巴" pos:[258,58] width:54 height:24 tooltip:"惯性更强、整体感更明显，适合尾巴类骨链。"

    groupBox grpMain "常规参数" pos:[10,105] width:310 height:170
    label lSoft "柔软度" pos:[22,130] width:58 height:16
    slider sSoft "" pos:[82,126] width:140 range:[0,20,15] type:#integer ticks:0 tooltip:"柔软度：实测越小越软、越布料；越大越硬、越像绳/硬带。"
    spinner pSoft "" pos:[220,126] width:80 range:[0,1,0.75] type:#float scale:0.05
    label lGravity "重力" pos:[22,162] width:58 height:16
    slider sGravity "" pos:[82,158] width:140 range:[0,20,11] type:#integer ticks:0 tooltip:"重力：控制下垂和重量感，越大越下坠。"
    spinner pGravity "" pos:[220,158] width:80 range:[0,1,0.55] type:#float scale:0.05
    label lInertia "惯性" pos:[22,194] width:58 height:16
    slider sInertia "" pos:[82,190] width:140 range:[0,20,14] type:#integer ticks:0 tooltip:"惯性：控制甩动和停下后的回摆，越大甩动越明显。"
    spinner pInertia "" pos:[220,190] width:80 range:[0,1,0.70] type:#float scale:0.05
    label lDamping "阻尼" pos:[22,226] width:58 height:16
    slider sDamping "" pos:[82,222] width:140 range:[0,20,11] type:#integer ticks:0 tooltip:"阻尼：越大越快停、越沉稳；越小越弹、越飘。"
    spinner pDamping "" pos:[220,222] width:80 range:[0,1,0.55] type:#float scale:0.05
    label lFollow "跟随" pos:[22,258] width:58 height:16
    slider sFollow "" pos:[82,254] width:140 range:[0,20,15] type:#integer ticks:0 tooltip:"跟随：控制贴近原动画/输入姿态。越高越听话，越低越自由。"
    spinner pFollow "" pos:[220,254] width:80 range:[0,1,0.75] type:#float scale:0.05

    groupBox grpStart "首根模式 / 解算范围" pos:[10,285] width:310 height:78
    radioButtons rdoFirst "模式:" labels:#("统一处理", "单独处理", "逐骨单独") columns:3 pos:[22,305] default:2 tooltip:"逐骨单独：每根骨骼依次作为局部首根解算，适合高动态稳定测试。"
    checkBox chkCustomRange "自定义帧范围" pos:[22,337] width:98 height:18 checked:false tooltip:"关闭时使用 3ds Max 当前动画范围；开启后仅采样、解算并写入指定帧范围。"
    label lStartFrame "" pos:[120,338] width:1 height:16 visible:false
    spinner pStartFrame "" pos:[120,334] width:82 range:[-100000,100000,0] type:#integer scale:1 enabled:false
    label lRangeTo "至" pos:[207,338] width:14 height:16
    label lEndFrame "" pos:[222,338] width:1 height:16 visible:false
    spinner pEndFrame "" pos:[225,334] width:85 range:[-100000,100000,100] type:#integer scale:1 enabled:false

    groupBox grpGround "地面 / 循环" pos:[10,373] width:310 height:78
    checkBox chkGround "启用地面碰撞" pos:[22,394] width:120 height:18 checked:false tooltip:"启用后会把骨链限制在指定地面高度之上。"
    label lGroundHeight "高度" pos:[205,394] width:35 height:16
    spinner pGround "" pos:[220,394] width:80 range:[-100000,100000,0.0] type:#float scale:0.1 tooltip:"地面高度，默认 0 对应世界网格。"
    dropdownList ddlLoopMode "" items:#("关闭循环", "收尾相同", "解算周期循环") pos:[22,424] width:95 selection:1 tooltip:"收尾相同会混合回首帧；解算周期循环会预热完整动力系统并输出稳定周期。"
    checkBox chkCollision "碰人体" pos:[122,428] width:55 height:18 checked:false tooltip:"启用人体胶囊碰撞。碰撞体在 碰撞设置 中添加。"
    label lLoopParam "循环" pos:[205,424] width:35 height:16
    spinner pLoopFrames "" pos:[220,424] width:80 range:[1,10000,12] type:#integer scale:1 tooltip:"收尾相同模式的混合帧数。"
    spinner pCycleWarmup "" pos:[220,424] width:80 range:[1,8,3] type:#integer scale:1 tooltip:"解算周期循环至少预热轮数，完整支持所有解算和碰撞。" visible:false

    checkBox chkAdv "显示高级参数" pos:[12,459] width:140 height:18 checked:false tooltip:"显示 Spring Solver 技术参数，普通调节可保持关闭。"
    groupBox grpAdv "高级参数" pos:[10,487] width:310 height:345
    checkBox chkSpring "启用 Spring Solver" pos:[22,509] width:138 height:18 checked:true tooltip:"开启新弹簧质点算法；关闭则使用旧算法。"
    dropdownList ddlSpringAlgo "" items:#("Mass-Spring", "PBD/Verlet") pos:[170,506] width:150 selection:1 tooltip:"高级算法切换：保留当前 Mass-Spring，也可切到 PBD/Verlet。"
    label lStiff "弹簧硬度" pos:[22,536] width:68 height:16
    slider sStiff "" pos:[92,532] width:130 range:[0,20,10] type:#integer ticks:0 tooltip:"弹簧硬度：越高越硬、更像绳；越低越软、更像布。"
    spinner pStiff "" pos:[220,532] width:80 range:[0,1,0.50] type:#float scale:0.05
    label lBend "弯曲保持" pos:[22,563] width:68 height:16
    slider sBend "" pos:[92,559] width:130 range:[0,20,9] type:#integer ticks:0 tooltip:"弯曲保持：控制中段抗折叠和曲率连续，越高越整体。"
    spinner pBend "" pos:[220,559] width:80 range:[0,1,0.45] type:#float scale:0.05
    label lSDamp "弹簧阻尼" pos:[22,590] width:68 height:16
    slider sSDamp "" pos:[92,586] width:130 range:[0,20,11] type:#integer ticks:0 tooltip:"弹簧阻尼：控制弹簧震荡衰减，越高越稳。"
    spinner pSDamp "" pos:[220,586] width:80 range:[0,1,0.55] type:#float scale:0.05
    label lAir "空气阻尼" pos:[22,617] width:68 height:16
    slider sAir "" pos:[92,613] width:130 range:[0,20,9] type:#integer ticks:0 tooltip:"空气阻尼：整体速度衰减，越高越快收住。"
    spinner pAir "" pos:[220,613] width:80 range:[0,1,0.45] type:#float scale:0.05
    label lVel "速度上限" pos:[22,644] width:68 height:16
    slider sVel "" pos:[92,640] width:130 range:[0,30,15] type:#integer ticks:0 tooltip:"速度上限：限制最大甩动速度，太低甩不动，太高易过冲。"
    spinner pVel "" pos:[220,640] width:80 range:[0,1.5,0.75] type:#float scale:0.05
    label lGuide "姿态回拉" pos:[22,671] width:68 height:16
    slider sGuide "" pos:[92,667] width:130 range:[0,20,9] type:#integer ticks:0 tooltip:"姿态回拉：回参考姿态/输入姿态的力，越高越贴原动画。"
    spinner pGuide "" pos:[220,667] width:80 range:[0,1,0.45] type:#float scale:0.05
    label lPIter "PBD迭代" pos:[22,536] width:68 height:16
    spinner pPIter "" pos:[220,532] width:80 range:[1,8,1] type:#integer scale:1 tooltip:"PBD子步/约束迭代强度：越高越稳但更硬。"
    label lPBend "PBD弯曲" pos:[22,563] width:68 height:16
    slider sPBend "" pos:[92,559] width:130 range:[0,20,6] type:#integer ticks:0 tooltip:"PBD弯曲保持：越高越保持曲率和整体形状。"
    spinner pPBend "" pos:[220,559] width:80 range:[0,1,0.28] type:#float scale:0.05
    label lPDamp "PBD阻尼" pos:[22,590] width:68 height:16
    slider sPDamp "" pos:[92,586] width:130 range:[0,20,4] type:#integer ticks:0 tooltip:"PBD阻尼：越高越快消除抖动，过高会不飘。"
    spinner pPDamp "" pos:[220,586] width:80 range:[0,1,0.22] type:#float scale:0.05
    label lPIner "PBD惯性" pos:[22,617] width:68 height:16
    slider sPIner "" pos:[92,613] width:130 range:[0,30,9] type:#integer ticks:0 tooltip:"PBD惯性：根部高动态对尾部的拖拽/甩动输入。"
    spinner pPIner "" pos:[220,613] width:80 range:[0,1.5,0.45] type:#float scale:0.05
    label lPMax "PBD步长" pos:[22,644] width:68 height:16
    slider sPMax "" pos:[92,640] width:130 range:[1,30,14] type:#integer ticks:0 tooltip:"PBD最大单步位移：越小越稳，过小会像被拽住。"
    spinner pPMax "" pos:[220,640] width:80 range:[0.05,1.5,0.70] type:#float scale:0.05
    label lPGuide "PBD回拉" pos:[22,671] width:68 height:16
    slider sPGuide "" pos:[92,667] width:130 range:[0,20,6] type:#integer ticks:0 tooltip:"PBD形状回拉：越高越贴参考姿态。"
    spinner pPGuide "" pos:[220,667] width:80 range:[0,1,0.28] type:#float scale:0.05
    checkBox chkPBDHier "启用分层解算" pos:[22,701] width:160 height:18 checked:false tooltip:"高密度骨链使用两层解算：Mass-Spring为粗层Spring+细层PBD，PBD为粗层PBD+细层PBD。"

    groupBox grpWind "自然风场" pos:[14,726] width:302 height:142
    checkBox chkWind "启用" pos:[24,747] width:50 height:18 checked:false
    dropdownList ddlWindSpace "" items:#("世界方向", "局部轴向") pos:[78,744] width:95 selection:1
    label lWindStrength "强度" pos:[178,748] width:34 height:16
    spinner pWindStrength "" pos:[216,744] width:94 range:[0,5,2.0] type:#float scale:0.05
    label lWindWorld "世界 XYZ" pos:[24,778] width:54 height:16 tooltip:"XYZ 指定目标世界方向；最大绝对值控制转向该方向的角度比例，风速由强度控制。"
    label lWindX "X" pos:[80,778] width:10 height:16
    spinner pWindX "" pos:[92,774] width:64 range:[-1,1,1.0] type:#float scale:0.1 tooltip:"目标方向 X；XYZ 最大绝对值控制转向目标风向的角度比例。"
    label lWindY "Y" pos:[158,778] width:10 height:16
    spinner pWindY "" pos:[170,774] width:64 range:[-1,1,1.0] type:#float scale:0.1 tooltip:"目标方向 Y；XYZ 最大绝对值控制转向目标风向的角度比例。"
    label lWindZ "Z" pos:[236,778] width:10 height:16
    spinner pWindZ "" pos:[248,774] width:62 range:[-1,1,0.0] type:#float scale:0.1 tooltip:"目标方向 Z；XYZ 最大绝对值控制转向目标风向的角度比例。"
    label lWindLocal "局部轴向" pos:[24,778] width:54 height:16 visible:false
    dropdownList ddlWindAxis "" items:#("+X", "-X", "+Y", "-Y", "+Z", "-Z") pos:[78,774] width:95 selection:1 visible:false
    label lWindLocalAmount "轴向量" pos:[178,778] width:44 height:16 visible:false
    spinner pWindLocalAmount "" pos:[226,774] width:84 range:[0,1,1.0] type:#float scale:0.05 visible:false tooltip:"控制从当前骨段方向转向所选局部轴的角度比例；不缩放风速。"
    label lWindGust "阵风" pos:[24,810] width:30 height:16
    spinner pWindGust "" pos:[58,806] width:64 range:[0,1,1.0] type:#float scale:0.05
    label lWindFreq "频率" pos:[126,810] width:30 height:16
    spinner pWindFreq "" pos:[160,806] width:64 range:[0.05,10,2.0] type:#float scale:0.05
    label lWindPulse "脉冲" pos:[228,810] width:30 height:16
    spinner pWindPulse "" pos:[262,806] width:48 range:[0,1,1.0] type:#float scale:0.05 tooltip:"脉冲：控制波浪力量的稳定程度。0 为均匀稳定输出，1 为当前忽强忽弱的自然风。"
    label lWindChainGradient "链渐变" pos:[24,842] width:44 height:16
    spinner pWindChainGradient "" pos:[72,838] width:138 range:[-1,1,0.0] type:#float scale:0.05 tooltip:"控制转向角度沿根尾的分布：-1 根弱尾强，0 一致，1 根强尾弱；不缩放风速。"

    button btnBake "写入参数并测试" pos:[10,490] width:150 height:28
    button btnReload "重新加载界面" pos:[170,490] width:150 height:28
    button btnUiMode "简化工具栏" pos:[10,595] width:310 height:28
    button btnUiOrient "打开工具栏" pos:[170,595] width:150 height:28
    button btnSelectSet "选择集 / Pose" pos:[10,525] width:150 height:28
    button btnAnimationTools "动画工具" pos:[170,525] width:150 height:28
    button btnCollisionSet "碰撞设置" pos:[10,560] width:150 height:28
    progressBar pbProgress "" pos:[10,627] width:310 height:6 value:0 color:(color 70 155 255)

    fn settingsPath = (@"C:\Users\13037\Desktop\MAX-AutoBoneS\autobones_settings.json")
    fn windowStatePath = (@"C:\Users\13037\Desktop\MAX-AutoBoneS\autobones_window_state.ini")
    fn pythonPath = (@"C:\Users\13037\Desktop\MAX-AutoBoneS\run_autobones_bake.py")
    fn uiPath = (@"C:\Users\13037\Desktop\MAX-AutoBoneS\autobones_ui.ms")
    fn selectSetUiPath = (@"C:\Users\13037\Desktop\MAX-AutoBoneS\autobones_selection_set_ui.ms")
    fn collisionUiPath = (@"C:\Users\13037\Desktop\MAX-AutoBoneS\autobones_collision_ui.ms")
    fn animationToolsUiPath = (@"C:\Users\13037\Desktop\MAX-AutoBoneS\autobones_animation_tools_ui.ms")
    fn c01 v = (amax 0.0 (amin 1.0 v))
    fn snap v = (((floor (v * 20.0 + 0.5)) as float) / 20.0)
    fn setPair s p v m = (local x=snap v; if x<0 do x=0; if x>m do x=m; p.value=x; s.value=(floor (x*20.0+0.5)) as integer)
    fn v01 n = ((n as float)/20.0)

    local uiDisplayMode = 0
    local uiToolbarHorizontal = true

    fn showWindDirection onoff =
    (
        local showWorld = onoff and ddlWindSpace.selection == 1
        local showLocal = onoff and ddlWindSpace.selection == 2
        lWindWorld.visible=showWorld; lWindX.visible=showWorld; pWindX.visible=showWorld; lWindY.visible=showWorld; pWindY.visible=showWorld; lWindZ.visible=showWorld; pWindZ.visible=showWorld
        lWindLocal.visible=showLocal; ddlWindAxis.visible=showLocal; lWindLocalAmount.visible=showLocal; pWindLocalAmount.visible=showLocal
    )

    fn setPresetVisible v =
    (
        grpPreset.visible=v; btnSoft.visible=v; btnHeavy.visible=v; btnRibbon.visible=v; btnRope.visible=v; btnTail.visible=v
    )

    fn setMainVisible v =
    (
        grpMain.visible=v
        lSoft.visible=v; sSoft.visible=v; pSoft.visible=v
        lGravity.visible=v; sGravity.visible=v; pGravity.visible=v
        lInertia.visible=v; sInertia.visible=v; pInertia.visible=v
        lDamping.visible=v; sDamping.visible=v; pDamping.visible=v
        lFollow.visible=v; sFollow.visible=v; pFollow.visible=v
    )

    fn setStartVisible v =
    (
        grpStart.visible=v; rdoFirst.visible=v; chkCustomRange.visible=v; lStartFrame.visible=false; pStartFrame.visible=v; lRangeTo.visible=v; lEndFrame.visible=false; pEndFrame.visible=v
    )

    fn setGroundVisible v =
    (
        grpGround.visible=v; chkGround.visible=v; lGroundHeight.visible=v; pGround.visible=v; ddlLoopMode.visible=v; chkCollision.visible=v; lLoopParam.visible=(v and ddlLoopMode.selection != 1)
        lLoopParam.text=if ddlLoopMode.selection == 3 then "预热" else "循环"
        pLoopFrames.visible=(v and ddlLoopMode.selection == 2); pCycleWarmup.visible=(v and ddlLoopMode.selection == 3)
    )

    fn setAdvancedVisible v =
    (
        grpAdv.visible=v; chkSpring.visible=v; ddlSpringAlgo.visible=v
        local showMass = v and (ddlSpringAlgo.selection == 1)
        local showPBD = v and (ddlSpringAlgo.selection == 2)
        lStiff.visible=showMass; sStiff.visible=showMass; pStiff.visible=showMass
        lBend.visible=showMass; sBend.visible=showMass; pBend.visible=showMass
        lSDamp.visible=showMass; sSDamp.visible=showMass; pSDamp.visible=showMass
        lAir.visible=showMass; sAir.visible=showMass; pAir.visible=showMass
        lVel.visible=showMass; sVel.visible=showMass; pVel.visible=showMass
        lGuide.visible=showMass; sGuide.visible=showMass; pGuide.visible=showMass
        lPIter.visible=showPBD; pPIter.visible=showPBD
        lPBend.visible=showPBD; sPBend.visible=showPBD; pPBend.visible=showPBD
        lPDamp.visible=showPBD; sPDamp.visible=showPBD; pPDamp.visible=showPBD
        lPIner.visible=showPBD; sPIner.visible=showPBD; pPIner.visible=showPBD
        lPMax.visible=showPBD; sPMax.visible=showPBD; pPMax.visible=showPBD
        lPGuide.visible=showPBD; sPGuide.visible=showPBD; pPGuide.visible=showPBD
        chkPBDHier.visible=v
        grpWind.visible=v; chkWind.visible=v; ddlWindSpace.visible=v; lWindStrength.visible=v; pWindStrength.visible=v
        lWindGust.visible=v; pWindGust.visible=v; lWindFreq.visible=v; pWindFreq.visible=v; lWindPulse.visible=v; pWindPulse.visible=v; lWindChainGradient.visible=v; pWindChainGradient.visible=v
        showWindDirection v
    )

    fn setActionButtonsVisible v =
    (
        btnBake.visible=v; btnSelectSet.visible=v; btnAnimationTools.visible=v; btnCollisionSet.visible=v; btnUiMode.visible=v; btnUiOrient.visible=v; pbProgress.visible=v
    )

    fn layoutFullCompact =
    (
        try(setDialogSize AutoBoneS_UI [330,640])catch()
        btnBake.width=150; btnReload.width=150; btnSelectSet.width=150; btnAnimationTools.width=150; btnCollisionSet.width=150; btnUiMode.width=310; btnUiOrient.width=150
        btnBake.pos=[10,490]
        btnReload.pos=[170,490]
        btnSelectSet.pos=[10,525]
        btnAnimationTools.pos=[170,525]
        btnCollisionSet.pos=[10,560]
        btnUiMode.pos=[10,595]
        btnUiOrient.pos=[170,595]
        pbProgress.pos=[10,627]
    )

    fn layoutFullAdvanced =
    (
        try(setDialogSize AutoBoneS_UI [330,1032])catch()
        btnBake.width=150; btnReload.width=150; btnSelectSet.width=150; btnAnimationTools.width=150; btnCollisionSet.width=150; btnUiMode.width=310; btnUiOrient.width=150
        btnBake.pos=[10,875]
        btnReload.pos=[170,875]
        btnSelectSet.pos=[10,910]
        btnAnimationTools.pos=[170,910]
        btnCollisionSet.pos=[10,945]
        btnUiMode.pos=[10,980]
        btnUiOrient.pos=[170,980]
        pbProgress.pos=[10,1014]
    )

    fn restoreFullPositions =
    (
        lSoft.pos=[22,130]; sSoft.pos=[82,126]; pSoft.pos=[300,126]
        lGravity.pos=[22,162]; sGravity.pos=[82,158]; pGravity.pos=[300,158]
        lInertia.pos=[22,194]; sInertia.pos=[82,190]; pInertia.pos=[300,190]
        lDamping.pos=[22,226]; sDamping.pos=[82,222]; pDamping.pos=[300,222]
        lFollow.pos=[22,258]; sFollow.pos=[82,254]; pFollow.pos=[300,254]
        chkGround.pos=[22,394]; lGroundHeight.pos=[205,394]; pGround.pos=[300,394]; ddlLoopMode.pos=[22,424]; chkCollision.pos=[122,428]
        lLoopParam.pos=[205,424]; pLoopFrames.pos=[300,424]; pCycleWarmup.pos=[300,424]
    )

    fn restoreFullLayout =
    (
        lblInfo.visible=true
        setPresetVisible true
        setMainVisible true
        setStartVisible true
        setGroundVisible true
        chkAdv.visible=true
        btnReload.visible=true
        setActionButtonsVisible true
        restoreFullPositions()
        btnUiMode.text="简化工具栏"
        btnUiOrient.visible=false
        setAdvancedVisible chkAdv.checked
        if chkAdv.checked then layoutFullAdvanced() else layoutFullCompact()
    )

    fn hideAllForSimple =
    (
        lblInfo.visible=false
        setPresetVisible false
        setMainVisible false
        setStartVisible false
        setGroundVisible false
        chkAdv.visible=false
        btnReload.visible=false
        setAdvancedVisible false
        setActionButtonsVisible true
    )

    fn layoutSimpleHorizontal =
    (
        hideAllForSimple()
        try(setDialogSize AutoBoneS_UI [920,132])catch()
        lSoft.visible=true; pSoft.visible=true
        lGravity.visible=true; pGravity.visible=true
        lInertia.visible=true; pInertia.visible=true
        lDamping.visible=true; pDamping.visible=true
        lFollow.visible=true; pFollow.visible=true
        chkGround.visible=true; chkCollision.visible=true; ddlLoopMode.visible=true
        lSoft.pos=[10,14]; pSoft.pos=[130,10]
        lGravity.pos=[160,14]; pGravity.pos=[280,10]
        lInertia.pos=[310,14]; pInertia.pos=[430,10]
        lDamping.pos=[460,14]; pDamping.pos=[580,10]
        lFollow.pos=[610,14]; pFollow.pos=[730,10]
        chkGround.pos=[10,46]
        chkCollision.pos=[145,46]
        ddlLoopMode.pos=[230,42]
        btnBake.pos=[10,78]
        btnSelectSet.pos=[160,78]
        btnAnimationTools.pos=[310,78]
        btnCollisionSet.pos=[460,78]
        btnUiMode.pos=[610,78]
        btnUiOrient.pos=[760,78]
        btnBake.width=142; btnSelectSet.width=142; btnAnimationTools.width=142; btnCollisionSet.width=142; btnUiMode.width=142; btnUiOrient.width=142
        pbProgress.pos=[10,116]
        btnUiMode.text="完整显示"
        btnUiOrient.text="纵向布局"
    )

    fn layoutSimpleVertical =
    (
        hideAllForSimple()
        try(setDialogSize AutoBoneS_UI [230,374])catch()
        lSoft.visible=true; pSoft.visible=true
        lGravity.visible=true; pGravity.visible=true
        lInertia.visible=true; pInertia.visible=true
        lDamping.visible=true; pDamping.visible=true
        lFollow.visible=true; pFollow.visible=true
        chkGround.visible=true; chkCollision.visible=true; ddlLoopMode.visible=true
        lSoft.pos=[10,14]; pSoft.pos=[144,10]
        lGravity.pos=[10,44]; pGravity.pos=[144,40]
        lInertia.pos=[10,74]; pInertia.pos=[144,70]
        lDamping.pos=[10,104]; pDamping.pos=[144,100]
        lFollow.pos=[10,134]; pFollow.pos=[144,130]
        chkGround.pos=[10,164]
        chkCollision.pos=[10,194]
        ddlLoopMode.pos=[10,222]
        btnBake.pos=[10,258]
        btnSelectSet.pos=[10,290]
        btnAnimationTools.pos=[10,322]
        btnCollisionSet.pos=[10,354]
        btnUiMode.pos=[10,386]
        btnUiOrient.pos=[10,418]
        btnBake.width=200; btnSelectSet.width=200; btnAnimationTools.width=200; btnCollisionSet.width=200; btnUiMode.width=200; btnUiOrient.width=200
        try(setDialogSize AutoBoneS_UI [230,466])catch()
        pbProgress.pos=[10,452]
        btnUiMode.text="完整显示"
        btnUiOrient.text="横向布局"
    )

    fn refreshUILayout =
    (
        if uiDisplayMode == 0 then restoreFullLayout()
        else if uiToolbarHorizontal then layoutSimpleHorizontal()
        else layoutSimpleVertical()
    )

    fn toggleDisplayMode =
    (
        uiDisplayMode = if uiDisplayMode == 0 then 1 else 0
        refreshUILayout()
    )

    fn toggleToolbarOrientation =
    (
        uiToolbarHorizontal = not uiToolbarHorizontal
        refreshUILayout()
    )

    fn showAdv onoff =
    (
        if uiDisplayMode == 0 then
        (
            setAdvancedVisible onoff
            if onoff then layoutFullAdvanced() else layoutFullCompact()
        )
        else refreshUILayout()
    )

    fn enterToolbarMode =
    (
        try
        (
            global AutoBoneS_ToolValues
            AutoBoneS_ToolValues = #(pSoft.value, pGravity.value, pInertia.value, pDamping.value, pFollow.value, chkGround.checked, chkCollision.checked, ddlLoopMode.selection)
            fileIn @"C:\Users\13037\Desktop\MAX-AutoBoneS\autobones_toolbar_ui.ms"
            destroyDialog AutoBoneS_UI
        )catch()
    )

    fn preset i =
    (
        case i of
        (
            1:(setPair sSoft pSoft .10 1; setPair sGravity pGravity .55 1; setPair sInertia pInertia .55 1; setPair sDamping pDamping .62 1; setPair sFollow pFollow .62 1; setPair sBend pBend .28 1)
            2:(setPair sSoft pSoft .35 1; setPair sGravity pGravity .82 1; setPair sInertia pInertia .45 1; setPair sDamping pDamping .78 1; setPair sFollow pFollow .70 1; setPair sBend pBend .42 1)
            3:(setPair sSoft pSoft .25 1; setPair sGravity pGravity .45 1; setPair sInertia pInertia .72 1; setPair sDamping pDamping .48 1; setPair sFollow pFollow .72 1; setPair sBend pBend .38 1)
            4:(setPair sSoft pSoft .85 1; setPair sGravity pGravity .45 1; setPair sInertia pInertia .72 1; setPair sDamping pDamping .38 1; setPair sFollow pFollow .82 1; setPair sBend pBend .72 1)
            5:(setPair sSoft pSoft .60 1; setPair sGravity pGravity .35 1; setPair sInertia pInertia .82 1; setPair sDamping pDamping .42 1; setPair sFollow pFollow .78 1; setPair sBend pBend .58 1)
        )
    )

    fn springStiff = (if chkAdv.checked then pStiff.value else c01 ((1.0-pSoft.value)*.65 + pBend.value*.25))
    fn springBend = (pBend.value)
    fn springDamp = (if chkAdv.checked then pSDamp.value else c01 (pDamping.value*.80 + (1.0-pSoft.value)*.12))
    fn springAir = (if chkAdv.checked then pAir.value else c01 (pDamping.value*.75 + pGravity.value*.10))
    fn springInertia = (amax 0.0 (amin 1.5 (pInertia.value*1.05)))
    fn springVelocity = (if chkAdv.checked then pVel.value else amax 0.0 (amin 1.5 (pInertia.value*(.45+pSoft.value*.45))))
    fn springGuide = (if chkAdv.checked then pGuide.value else c01 pFollow.value)

    fn validateFrameRange =
    (
        if chkCustomRange.checked and pStartFrame.value > pEndFrame.value then
        (
            messageBox "开始帧不能大于结束帧，请重新设置解算范围。" title:"AutoBoneS"
            false
        )
        else true
    )

    fn writeSettings =
    (
        local f=createFile (settingsPath())
        format "{\n" to:f
        format "  \"softness\": %,\n" pSoft.value to:f
        format "  \"gravity_amount\": %,\n" pGravity.value to:f
        format "  \"inertia_amount\": %,\n" (pInertia.value*3.0) to:f
        format "  \"motion_scale\": %,\n" (0.35+pInertia.value*1.65) to:f
        format "  \"cloth_amount\": %,\n" pDamping.value to:f
        format "  \"follow_amount\": %,\n" pFollow.value to:f
        format "  \"curve_preset\": 2,\n" to:f
        format "  \"curve_exponent\": 1.0,\n" to:f
        format "  \"curve_tail_gain\": %,\n" (0.75+pInertia.value*.45) to:f
        format "  \"first_frame_mode\": %,\n" (rdoFirst.state-1) to:f
        format "  \"custom_frame_range_enabled\": %,\n" chkCustomRange.checked to:f
        format "  \"solve_start_frame\": %,\n" pStartFrame.value to:f
        format "  \"solve_end_frame\": %,\n" pEndFrame.value to:f
        format "  \"spring_solver_enabled\": %,\n" chkSpring.checked to:f
        format "  \"spring_stiffness\": %,\n" (springStiff()) to:f
        format "  \"spring_bend\": %,\n" (springBend()) to:f
        format "  \"spring_damping\": %,\n" (springDamp()) to:f
        format "  \"spring_air_damping\": %,\n" (springAir()) to:f
        format "  \"spring_inertia\": %,\n" (springInertia()) to:f
        format "  \"spring_velocity\": %,\n" (springVelocity()) to:f
        format "  \"spring_guide\": %,\n" (springGuide()) to:f
        format "  \"spring_algorithm\": %,\n" (ddlSpringAlgo.selection-1) to:f
        format "  \"pbd_iterations\": %,\n" pPIter.value to:f
        format "  \"pbd_bend\": %,\n" pPBend.value to:f
        format "  \"pbd_damping\": %,\n" pPDamp.value to:f
        format "  \"pbd_inertia\": %,\n" pPIner.value to:f
        format "  \"pbd_max_step\": %,\n" pPMax.value to:f
        format "  \"pbd_guide\": %,\n" pPGuide.value to:f
        format "  \"pbd_hierarchical_enabled\": %,\n" chkPBDHier.checked to:f
        format "  \"bake_mode\": 1,\n  \"joint_radius\": 1.0,\n" to:f
        format "  \"ground_enabled\": %,\n" chkGround.checked to:f
        format "  \"ground_height\": %,\n" pGround.value to:f
        format "  \"loop_closure_enabled\": %,\n" (ddlLoopMode.selection == 2) to:f
        format "  \"loop_mode\": %,\n" (ddlLoopMode.selection-1) to:f
        format "  \"simulation_cycle_warmup\": %,\n" pCycleWarmup.value to:f
        format "  \"simulation_cycle_max_iterations\": %,\n" (amax pCycleWarmup.value 6) to:f
        format "  \"simulation_cycle_space\": 1,\n" to:f
        format "  \"loop_closure_frames\": %,\n" pLoopFrames.value to:f
        format "  \"collision_enabled\": %,\n" chkCollision.checked to:f
        format "  \"wind_enabled\": %,\n" chkWind.checked to:f
        format "  \"wind_space\": %,\n" (ddlWindSpace.selection-1) to:f
        format "  \"wind_strength\": %,\n" pWindStrength.value to:f
        format "  \"wind_world_x\": %,\n" pWindX.value to:f
        format "  \"wind_world_y\": %,\n" pWindY.value to:f
        format "  \"wind_world_z\": %,\n" pWindZ.value to:f
        format "  \"wind_local_axis\": %,\n" (ddlWindAxis.selection-1) to:f
        format "  \"wind_local_amount\": %,\n" pWindLocalAmount.value to:f
        format "  \"wind_gust\": %,\n" pWindGust.value to:f
        format "  \"wind_frequency\": %,\n" pWindFreq.value to:f
        format "  \"wind_spatial\": 2.0,\n" to:f
        format "  \"wind_pulse\": %,\n" pWindPulse.value to:f
        format "  \"wind_chain_gradient\": %,\n" pWindChainGradient.value to:f
        format "  \"self_collision_enabled\": false\n}\n" to:f
        close f
    )

    fn runBakeFromToolbar =
    (
        if validateFrameRange() do
        (
            writeSettings()
            python.ExecuteFile (pythonPath())
        )
    )

    on sSoft changed v do pSoft.value=v01 v; on pSoft changed v do setPair sSoft pSoft v 1
    on sGravity changed v do pGravity.value=v01 v; on pGravity changed v do setPair sGravity pGravity v 1
    on sInertia changed v do pInertia.value=v01 v; on pInertia changed v do setPair sInertia pInertia v 1
    on sDamping changed v do pDamping.value=v01 v; on pDamping changed v do setPair sDamping pDamping v 1
    on sFollow changed v do pFollow.value=v01 v; on pFollow changed v do setPair sFollow pFollow v 1
    on sStiff changed v do pStiff.value=v01 v; on pStiff changed v do setPair sStiff pStiff v 1
    on sBend changed v do pBend.value=v01 v; on pBend changed v do setPair sBend pBend v 1
    on sSDamp changed v do pSDamp.value=v01 v; on pSDamp changed v do setPair sSDamp pSDamp v 1
    on sAir changed v do pAir.value=v01 v; on pAir changed v do setPair sAir pAir v 1
    on sVel changed v do pVel.value=v01 v; on pVel changed v do setPair sVel pVel v 1.5
    on sGuide changed v do pGuide.value=v01 v; on pGuide changed v do setPair sGuide pGuide v 1
    on sPBend changed v do pPBend.value=v01 v; on pPBend changed v do setPair sPBend pPBend v 1
    on sPDamp changed v do pPDamp.value=v01 v; on pPDamp changed v do setPair sPDamp pPDamp v 1
    on sPIner changed v do pPIner.value=((v as float)/20.0); on pPIner changed v do setPair sPIner pPIner v 1.5
    on sPMax changed v do pPMax.value=((v as float)/20.0); on pPMax changed v do setPair sPMax pPMax v 1.5
    on sPGuide changed v do pPGuide.value=v01 v; on pPGuide changed v do setPair sPGuide pPGuide v 1
    on chkCustomRange changed v do (pStartFrame.enabled=v; pEndFrame.enabled=v)
    on btnSoft pressed do preset 1; on btnHeavy pressed do preset 2; on btnRibbon pressed do preset 3; on btnRope pressed do preset 4; on btnTail pressed do preset 5
    on chkAdv changed v do showAdv v
    on btnUiMode pressed do enterToolbarMode()
    on btnUiOrient pressed do enterToolbarMode()
    on ddlSpringAlgo selected v do showAdv chkAdv.checked
    on ddlWindSpace selected v do if uiDisplayMode == 0 then showWindDirection chkAdv.checked
    on ddlLoopMode selected v do (lLoopParam.visible=((uiDisplayMode == 0) and v != 1); lLoopParam.text=if v==3 then "预热" else "循环"; pLoopFrames.visible=((v==2) and (uiDisplayMode == 0)); pCycleWarmup.visible=((v==3) and (uiDisplayMode == 0)))
    on AutoBoneS_UI open do
    (
        preset 3
        pStartFrame.value = (animationRange.start / ticksPerFrame) as integer
        pEndFrame.value = (animationRange.end / ticksPerFrame) as integer
        refreshUILayout()
        local sx = getINISetting (windowStatePath()) "MainWindow" "X"
        local sy = getINISetting (windowStatePath()) "MainWindow" "Y"
        if sx != "" and sy != "" do
        (
            try(setDialogPos AutoBoneS_UI [(sx as integer), (sy as integer)])catch()
        )
    )
    on AutoBoneS_UI close do
    (
        local p = getDialogPos AutoBoneS_UI
        setINISetting (windowStatePath()) "MainWindow" "X" (p.x as string)
        setINISetting (windowStatePath()) "MainWindow" "Y" (p.y as string)
    )
    on btnBake pressed do (if validateFrameRange() do (writeSettings(); python.ExecuteFile (pythonPath())))
    on btnReload pressed do
    (
        local reloadPath = @"C:\Users\13037\Desktop\MAX-AutoBoneS\autobones_ui.ms"
        global AutoBoneS_SilentLoad = false
        try(destroyDialog AutoBoneS_UI)catch()
        fileIn reloadPath
    )
    on btnSelectSet pressed do (fileIn (selectSetUiPath()))
    on btnAnimationTools pressed do (fileIn (animationToolsUiPath()))
    on btnCollisionSet pressed do (fileIn (collisionUiPath()))
)

if AutoBoneS_SilentLoad != true do createDialog AutoBoneS_UI
