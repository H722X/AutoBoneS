try(cui.unRegisterDialogBar AutoBoneS_AnimationTools_UI)catch()
try(destroyDialog AutoBoneS_AnimationTools_UI)catch()

global AutoBoneS_AnimationTools_Pos = undefined


rollout AutoBoneS_AnimationTools_UI "AutoBoneS 动画工具" width:300 height:340
(
    label lblSelection "选择对象：等待选择" pos:[8,8] width:284 height:18

    groupBox grpKeys "共享关键帧" pos:[8,30] width:284 height:46
    button btnShareKeys "共享关键帧" pos:[18,49] width:264 height:22

    groupBox grpLayers "动画层" pos:[8,82] width:284 height:46
    button btnCreateLayer "创建层" pos:[18,101] width:126 height:22
    button btnCollapseLayer "塌陷层" pos:[154,101] width:126 height:22

    groupBox grpSmooth "平滑帧" pos:[8,134] width:284 height:146
    label lblSmooth "强度" pos:[18,156] width:34 height:18
    spinner spSmooth "" pos:[52,153] width:78 range:[0,1,0.35] type:#float scale:0.05
    label lblPreserve "保留动态" pos:[140,156] width:58 height:18
    spinner spPreserve "" pos:[198,153] width:78 range:[0,1,0.80] type:#float scale:0.05
    dropdownList ddlSmoothMode "" items:#("整体平滑", "去抖动") pos:[18,177] width:126 height:22 selection:1
    dropdownList ddlSmoothAlgorithm "" items:#("局部趋势算法", "参考曲线算法") pos:[154,177] width:122 height:22 selection:1
    label lblJitterThreshold "抖动阈值" pos:[18,207] width:58 height:18
    spinner spJitterThreshold "" pos:[78,204] width:66 range:[0.05,5,1.00] type:#float scale:0.05 enabled:false
    label lblSampleStride "低采样间隔" pos:[154,207] width:70 height:18
    spinner spSampleStride "" pos:[226,204] width:50 range:[1,10,2] type:#integer scale:1 enabled:true
    checkBox chkSelectedCurves "仅选择曲线" pos:[18,231] width:122 height:18 checked:true
    button btnSmooth "平滑帧" pos:[18,253] width:258 height:22

    label lblParameterHelp "高级参数仅对参考曲线算法生效；阈值越大越保守，间隔越大越低频" pos:[18,278] width:258 height:18

    label lblStatus "就绪" pos:[8,312] width:284 height:18
    fn selectedNodes = for node in selection collect node
    fn updateSelection = lblSelection.text=("选择对象：" + (selection.count as string))
    fn fail text = (lblStatus.text=text; messageBox text title:"AutoBoneS 动画工具")
    fn checkSelection = if selection.count == 0 then (fail "请先选择对象。"; false) else true

    fn updateSmoothParameterState =
    (
        local referenceAlgorithm=(ddlSmoothAlgorithm.selection == 2)
        local overallMode=(ddlSmoothMode.selection == 1)
        spJitterThreshold.enabled=(referenceAlgorithm and not overallMode)
        spSampleStride.enabled=(referenceAlgorithm and overallMode)
    )

    fn timeToFrame value =
    (
        local frame=0
        try(frame=value.frame)catch(try(frame=value as integer)catch())
        frame
    )

    fn controllerSubCount ctrl =
    (
        local count=0
        try(count=ctrl.count)catch()
        if count == 0 do try(count=numSubs ctrl)catch()
        if count == 0 do try(count=getNumSubAnims ctrl)catch()
        count
    )

    fn controllerSub ctrl index =
    (
        local sub=undefined
        try(sub=ctrl.getSubCtrl index)catch()
        if sub == undefined do try(sub=ctrl[index])catch()
        if sub == undefined do try(sub=getSubAnim ctrl index)catch()
        sub
    )

    fn collectControllerKeyFrames ctrl result selectedOnly =
    (
        if ctrl == undefined then return result
        try
        (
            local count=numKeys ctrl
            if count != undefined and count > 0 then
            (
                if selectedOnly then
                (
                    local selectedCount=numSelKeys ctrl
                    if selectedCount > 0 do for keyIndex=1 to count where isKeySelected ctrl keyIndex do appendIfUnique result (timeToFrame (getKeyTime ctrl keyIndex))

                )
                else
                (
                    for keyIndex=1 to count do appendIfUnique result (timeToFrame (getKeyTime ctrl keyIndex))
                )
            )
        )catch()

        local subCount=controllerSubCount ctrl
        for subIndex=1 to subCount do
        (
            local sub=controllerSub ctrl subIndex
            if sub != undefined do collectControllerKeyFrames sub result selectedOnly
        )
        result
    )

    fn selectedKeyFramesForController ctrl =
    (
        local frames=#()
        if ctrl == undefined then return frames
        try
        (
            local count=numKeys ctrl
            if count != undefined and count > 0 do for keyIndex=1 to count where isKeySelected ctrl keyIndex do append frames (timeToFrame (getKeyTime ctrl keyIndex))
        )catch()
        sort frames
    )

    fn collectSelectedLeafTracks ctrl channel result =
    (
        if ctrl == undefined then return result
        local before=result.count
        local subCount=controllerSubCount ctrl
        for subIndex=1 to subCount do
        (
            local sub=controllerSub ctrl subIndex
            if sub != undefined do collectSelectedLeafTracks sub channel result
        )
        if result.count == before do
        (
            local frames=selectedKeyFramesForController ctrl
            if frames.count > 0 do append result #(ctrl, channel, frames)
        )
        result
    )

    fn isBipedNode node =
    (
        local result=false
        try(result=((classOf node) as string == "Biped_Object"))catch()
        result
    )

    fn isBipedCOM node =
    (
        local result=false
        try
        (
            local vertical=node.transform.controller.vertical.controller
            local horizontal=node.transform.controller.horizontal.controller
            result=(vertical != undefined and horizontal != undefined)
        )catch()
        result
    )

    fn collectBipedSelectedFrames ctrl result =
    (
        if ctrl == undefined then return result
        try
        (
            local count=numKeys ctrl
            if count > 0 do for keyIndex=1 to count where isKeySelected ctrl keyIndex do appendIfUnique result (timeToFrame (getKeyTime ctrl keyIndex))
        )catch()
        local subCount=controllerSubCount ctrl
        for subIndex=1 to subCount do
        (
            local sub=controllerSub ctrl subIndex
            if sub != undefined do collectBipedSelectedFrames sub result
        )
        result
    )

    fn bipedSelectedFrames node =
    (
        local frames=#()
        try(collectBipedSelectedFrames node.controller frames)catch()
        try(collectBipedSelectedFrames node.transform.controller frames)catch()
        sort frames
    )

    fn keyFrames selectedOnly =
    (
        local result=#()
        for node in selectedNodes() do
        (
            try(collectControllerKeyFrames node.position.controller result selectedOnly)catch()
            try(collectControllerKeyFrames node.rotation.controller result selectedOnly)catch()
            try(collectControllerKeyFrames node.scale.controller result selectedOnly)catch()
        )
        sort result
    )

    fn quatDotValue quatA quatB = quatA.x*quatB.x + quatA.y*quatB.y + quatA.z*quatB.z + quatA.w*quatB.w

    fn alignQuatTo reference value =
    (
        if quatDotValue reference value < 0.0 then (quat (-value.x) (-value.y) (-value.z) (-value.w)) else value
    )

    fn valueDistance valueA valueB =
    (
        local distance=0.0
        case (classOf valueA) of
        (
            Float:(distance=abs(valueB-valueA))
            Integer:(distance=abs(valueB-valueA))
            Point3:(distance=length(valueB-valueA))
            Quat:(distance=acos (amax -1.0 (amin 1.0 (abs (quatDotValue valueA valueB)))) * 2.0)
            default:(try(distance=length(valueB-valueA))catch())
        )
        distance
    )

    fn blendValue valueA valueB weight =
    (
        local w=amax 0.0 (amin 1.0 weight)
        case (classOf valueA) of
        (
            Quat:(slerp valueA (alignQuatTo valueA valueB) w)
            default:(valueA+(valueB-valueA)*w)
        )
    )

    fn trendValue valueA valueB alpha = blendValue valueA valueB alpha

    fn referenceMotionReverses previous current next =
    (
        local reversed=false
        case (classOf current) of
        (
            Float:(reversed=((current-previous)*(next-current) < 0.0))
            Integer:(reversed=((current-previous)*(next-current) < 0))
            Point3:(reversed=(dot (current-previous) (next-current) < 0.0))
            Quat:
            (
                local direct=valueDistance previous next
                local through=valueDistance previous current + valueDistance current next
                reversed=(through > direct*1.35 and through > 0.001)
            )
            default:(try(reversed=(dot (current-previous) (next-current) < 0.0))catch())
        )
        reversed
    )

    fn referenceStride count =
    (
        amax 1 spSampleStride.value
    )

    fn filteredAnchor values index =
    (
        if index <= 1 or index >= values.count then return values[index]
        local previous=values[amax 1 (index-1)]
        local next=values[amin values.count (index+1)]
        local localTrend=trendValue previous next 0.5
        blendValue values[index] localTrend 0.65
    )

    fn buildReferenceValues values =
    (
        local count=values.count
        local references=for value in values collect value
        if count < 3 then return references
        local stride=referenceStride count
        for pass=1 to 4 do
        (
            local source=for value in references collect value
            for index=2 to count-1 do
            (
                local leftIndex=amax 1 (index-stride)
                local rightIndex=amin count (index+stride)
                local nearTrend=trendValue source[index-1] source[index+1] 0.5
                local target=trendValue source[leftIndex] source[rightIndex] 0.5
                references[index]=blendValue source[index] (blendValue nearTrend target 0.45) 0.72
            )
            references[1]=values[1]
            references[count]=values[count]
        )
        references
    )

    fn referenceJitterMask values references preserve =
    (
        local mask=for value in values collect false
        if values.count < 4 then return mask
        local residuals=for i=1 to values.count collect valueDistance values[i] references[i]
        local curvatures=for i=1 to values.count collect 0.0
        local averageCurvature=0.0
        for i=2 to values.count-1 do
        (
            local localTrend=trendValue values[i-1] values[i+1] 0.5
            curvatures[i]=valueDistance values[i] localTrend
            averageCurvature+=curvatures[i]
        )
        averageCurvature/=amax 1 (values.count-2)
        local threshold=amax 0.00001 (averageCurvature*spJitterThreshold.value)
        for i=2 to values.count-1 do
        (
            local strong=(curvatures[i] > threshold or residuals[i] > threshold)
            local adjacent=(i > 2 and curvatures[i-1] > threshold) or (i < values.count-1 and curvatures[i+1] > threshold)
            if strong and adjacent do mask[i]=true
        )
        mask
    )

    fn limitedBlend original target amount maxDistance =
    (
        local weight=amount
        local distance=valueDistance original target
        if maxDistance > 0.0 and distance*weight > maxDistance do weight=maxDistance/distance
        blendValue original target weight
    )

    fn smoothReferenceValues values mode amount maxDistance =
    (
        local references=buildReferenceValues values
        local mask=if mode == 2 then referenceJitterMask values references spPreserve.value else (for value in values collect true)
        #(references,mask)
    )

    fn smoothReferenceStandardTrack track mode amount =
    (
        local ctrl=track[1]
        local frames=track[3]
        if frames.count < 3 then return 0
        local values=for frame in frames collect (at time frame ctrl.value)
        local result=smoothReferenceValues values mode amount 0.0
        local references=result[1]
        local mask=result[2]
        local changes=0
        for i=2 to frames.count-1 where mask[i] do
        (
            at time frames[i] with animate on ctrl.value=limitedBlend values[i] references[i] amount 0.0
            changes+=1
        )
        changes
    )

    fn standardTracksForNode node selectedCurves =
    (
        local tracks=#()
        try(collectSelectedLeafTracks node.position.controller #position tracks)catch()
        try(collectSelectedLeafTracks node.rotation.controller #rotation tracks)catch()
        try(collectSelectedLeafTracks node.scale.controller #scale tracks)catch()
        if not selectedCurves do
        (
            local merged=#()
            for track in tracks do for frame in track[3] do appendIfUnique merged frame
            sort merged
            tracks=#()
            if merged.count > 0 do
            (
                try(append tracks #(node.position.controller,#position,merged))catch()
                try(append tracks #(node.rotation.controller,#rotation,merged))catch()
                try(append tracks #(node.scale.controller,#scale,merged))catch()
            )
        )
        tracks
    )

    fn smoothReferenceStandardNode node mode selectedCurves amount =
    (
        local changes=0
        for track in standardTracksForNode node selectedCurves do changes+=smoothReferenceStandardTrack track mode amount
        changes
    )

    fn smoothReferenceBipedTransform node transformType frames mode amount =
    (
        if frames.count < 3 then return 0
        local values=for frame in frames collect (at time frame biped.getTransform node transformType)
        local result=smoothReferenceValues values mode amount 0.0
        local references=result[1]
        local mask=result[2]
        local maxDistance=if transformType == #rotation then 8.0 else 0.0
        local changes=0
        for i=2 to frames.count-1 where mask[i] do
        (
            local output=limitedBlend values[i] references[i] amount maxDistance
            at time frames[i] biped.setTransform node transformType output true
            changes+=1
        )
        changes
    )

    fn bipedParentRotation node =
    (
        local parentRotation=(quat 0 0 0 1)
        if node.parent != undefined do
        (
            try
            (
                if isBipedNode node.parent then parentRotation=biped.getTransform node.parent #rotation
                else parentRotation=node.parent.transform.rotationPart
            )catch(parentRotation=node.parent.transform.rotationPart)
        )
        parentRotation
    )

    fn bipedLocalRotationAt node frame =
    (
        at time frame
        (
            local worldRotation=biped.getTransform node #rotation
            worldRotation*(inverse (bipedParentRotation node))
        )
    )

    fn bipedWorldFromLocal node localRotation = localRotation*(bipedParentRotation node)

    fn smoothBipedLocalRotation node frames mode amount algorithm =
    (
        if frames.count < 3 then return 0
        local values=for frame in frames collect bipedLocalRotationAt node frame
        local references=#()
        local mask=#()
        if algorithm == 2 then
        (
            local result=smoothReferenceValues values mode amount 0.0
            references=result[1]
            mask=result[2]
        )
        else
        (
            references=for value in values collect value
            for i=2 to frames.count-1 do
            (
                local alpha=(frames[i]-frames[i-1]) as float / ((frames[i+1]-frames[i-1]) as float)
                references[i]=trendValue values[i-1] values[i+1] alpha
            )
            mask=if mode == 2 then referenceJitterMask values references spPreserve.value else (for value in values collect true)
        )
        local changes=0
        for i=2 to frames.count-1 where mask[i] do
        (
            local localOutput=limitedBlend values[i] references[i] amount 3.0
            at time frames[i]
            (
                local originalWorld=biped.getTransform node #rotation
                local worldOutput=bipedWorldFromLocal node localOutput
                biped.setTransform node #rotation worldOutput true
                local actualLocal=(biped.getTransform node #rotation)*(inverse (bipedParentRotation node))
                if valueDistance values[i] actualLocal > 4.0 then biped.setTransform node #rotation originalWorld true
                else changes+=1
            )
        )
        changes
    )

    fn smoothReferenceBipedNode node mode amount =
    (
        local changes=0
        if isBipedCOM node then
        (
            local positionFrames=#()
            local rotationFrames=#()
            try(collectBipedSelectedFrames node.transform.controller.vertical.controller positionFrames)catch()
            try(collectBipedSelectedFrames node.transform.controller.horizontal.controller positionFrames)catch()
            try(collectBipedSelectedFrames node.transform.controller.turning.controller rotationFrames)catch()
            sort positionFrames
            sort rotationFrames
            changes+=smoothReferenceBipedTransform node #pos positionFrames mode amount
            changes+=smoothReferenceBipedTransform node #rotation rotationFrames mode amount
        )
        else changes+=smoothBipedLocalRotation node (bipedSelectedFrames node) mode amount 2
        changes
    )

    fn motionReverses previous current next =
    (
        local reversed=false
        case (classOf current) of
        (
            Float:(reversed=((current-previous)*(next-current) < 0.0))
            Integer:(reversed=((current-previous)*(next-current) < 0))
            Point3:(reversed=(dot (current-previous) (next-current) < 0.0))
            Quat:
            (
                local direct=valueDistance previous next
                local through=valueDistance previous current + valueDistance current next
                reversed=(through > direct*1.35 and through > 0.001)
            )
            default:(try(reversed=(dot (current-previous) (next-current) < 0.0))catch())
        )
        reversed
    )

    fn jitterMask values preserve =
    (
        local mask=for value in values collect false
        if values.count < 4 then return mask
        local residuals=for i=1 to values.count collect 0.0
        local signs=for i=1 to values.count collect 0
        local thresholdScale=0.08+(preserve*0.22)
        for i=2 to values.count-1 do
        (
            local trend=trendValue values[i-1] values[i+1] 0.5
            residuals[i]=valueDistance values[i] trend
            signs[i]=if motionReverses values[i-1] values[i] values[i+1] then 1 else 0
        )
        for i=2 to values.count-2 do
        (
            local localMotion=valueDistance values[i-1] values[i+1]
            local threshold=amax 0.0001 (localMotion*thresholdScale)
            local consecutive=(residuals[i] > threshold and residuals[i+1] > threshold) or (i > 2 and residuals[i] > threshold and residuals[i-1] > threshold)
            if consecutive and signs[i] == 1 do mask[i]=true
        )
        mask
    )

    fn smoothStandardTrack track mode amount =
    (
        local ctrl=track[1]
        local frames=track[3]
        if frames.count < 3 then return 0
        local values=for frame in frames collect (at time frame ctrl.value)
        local mask=if mode == 2 then jitterMask values spPreserve.value else (for value in values collect true)
        local changes=0
        for i=2 to frames.count-1 where mask[i] do
        (
            local alpha=(frames[i]-frames[i-1]) as float / ((frames[i+1]-frames[i-1]) as float)
            local trend=trendValue values[i-1] values[i+1] alpha
            at time frames[i] with animate on ctrl.value=blendValue values[i] trend amount
            changes+=1
        )
        changes
    )

    fn smoothStandardNode node mode selectedCurves amount =
    (
        local tracks=#()
        try(collectSelectedLeafTracks node.position.controller #position tracks)catch()
        try(collectSelectedLeafTracks node.rotation.controller #rotation tracks)catch()
        try(collectSelectedLeafTracks node.scale.controller #scale tracks)catch()
        if not selectedCurves do
        (
            local merged=#()
            for track in tracks do for frame in track[3] do appendIfUnique merged frame
            sort merged
            tracks=#()
            if merged.count > 0 do
            (
                try(append tracks #(node.position.controller,#position,merged))catch()
                try(append tracks #(node.rotation.controller,#rotation,merged))catch()
                try(append tracks #(node.scale.controller,#scale,merged))catch()
            )
        )
        local changes=0
        for track in tracks do changes+=smoothStandardTrack track mode amount
        changes
    )

    fn smoothBipedTransform node transformType frames mode amount =
    (
        if frames.count < 3 then return 0
        local values=for frame in frames collect (at time frame biped.getTransform node transformType)
        local mask=if mode == 2 then jitterMask values spPreserve.value else (for value in values collect true)
        local changes=0
        for i=2 to frames.count-1 where mask[i] do
        (
            local alpha=(frames[i]-frames[i-1]) as float / ((frames[i+1]-frames[i-1]) as float)
            local trend=trendValue values[i-1] values[i+1] alpha
            local output=blendValue values[i] trend amount
            at time frames[i] biped.setTransform node transformType output true
            changes+=1
        )
        changes
    )

    fn smoothBipedNode node mode amount =
    (
        local changes=0
        if isBipedCOM node then
        (
            local positionFrames=#()
            local rotationFrames=#()
            try(collectBipedSelectedFrames node.transform.controller.vertical.controller positionFrames)catch()
            try(collectBipedSelectedFrames node.transform.controller.horizontal.controller positionFrames)catch()
            try(collectBipedSelectedFrames node.transform.controller.turning.controller rotationFrames)catch()
            sort positionFrames
            sort rotationFrames
            changes+=smoothBipedTransform node #pos positionFrames mode amount
            changes+=smoothBipedTransform node #rotation rotationFrames mode amount
        )
        else changes+=smoothBipedLocalRotation node (bipedSelectedFrames node) mode amount 1
        changes
    )

    fn controllerHasSelectedKeyAt ctrl frame =
    (
        if ctrl == undefined then return false
        local found=false
        try
        (
            local count=numKeys ctrl
            if count != undefined and count > 0 do
            (
                for keyIndex=1 to count while not found do
                (
                    if isKeySelected ctrl keyIndex and timeToFrame (getKeyTime ctrl keyIndex) == frame do found=true
                )
            )
        )catch()
        if not found do
        (
            local subCount=controllerSubCount ctrl
            for subIndex=1 to subCount while not found do
            (
                local sub=controllerSub ctrl subIndex
                if sub != undefined do found=controllerHasSelectedKeyAt sub frame
            )
        )
        found
    )

    fn addNodeKey node frame =
    (
        at time frame
        (

            try(addNewKey node.position.controller frame)catch()
            try(addNewKey node.rotation.controller frame)catch()
            try(addNewKey node.scale.controller frame)catch()
        )
    )

    fn collapseLayerControllers ctrl =
    (
        if ctrl == undefined then return 0
        local collapsed=0
        local isLayer=false
        try
        (
            local layer=ctrl.layer
            local count=layer.getCount()
            if count > 0 do
            (
                while count > 1 do
                (
                    layer.collapseLayer count
                    collapsed+=1
                    count=layer.getCount()
                )
                layer.disableLayer()
                collapsed+=1
                isLayer=true
            )
        )catch()
        if not isLayer do
        (
            local subCount=controllerSubCount ctrl
            for subIndex=1 to subCount do
            (
                local sub=controllerSub ctrl subIndex
                if sub != undefined do collapsed+=collapseLayerControllers sub
            )
        )
        collapsed
    )

    fn collapseNodeLayers node =
    (
        local collapsed=0
        try(collapsed+=collapseLayerControllers node.position.controller)catch()
        try(collapsed+=collapseLayerControllers node.rotation.controller)catch()
        try(collapsed+=collapseLayerControllers node.scale.controller)catch()



        collapsed
    )

    on btnShareKeys pressed do if checkSelection() do
    (
        local frames=keyFrames false
        if frames.count == 0 then fail "所选对象没有关键帧。"
        else
        (
            undo "共享关键帧" on
            (
                for node in selectedNodes() do for frame in frames do addNodeKey node frame
            )
            lblStatus.text=("已共享 " + (frames.count as string) + " 个关键帧时间")
        )
    )

    on btnCreateLayer pressed do if checkSelection() do
    (
        try
        (
            actionMan.executeAction 2053995757 "1"
            undo "创建动画层" on (actionMan.executeAction 2053995757 "3")
            lblStatus.text="已调用创建动画层，请在原生窗口中确认"
        )catch(fail ("创建动画层失败：" + (getCurrentException() as string)))
    )

    on btnCollapseLayer pressed do if checkSelection() do
    (
        try
        (
            local nodes=selectedNodes()
            local startFrame=timeToFrame animationRange.start
            local endFrame=timeToFrame animationRange.end
            local samples=for node in nodes collect #()
            for frame=startFrame to endFrame do
            (
                for nodeIndex=1 to nodes.count do append samples[nodeIndex] (at time frame nodes[nodeIndex].transform)
            )

            local collapsed=0
            undo "逐帧烘焙并塌陷动画层" on
            (
                for node in nodes do collapsed+=collapseNodeLayers node
                if collapsed > 0 do
                (
                    for frame=startFrame to endFrame do
                    (
                        local sampleIndex=frame-startFrame+1
                        at time frame with animate on
                        (
                            for nodeIndex=1 to nodes.count do nodes[nodeIndex].transform=samples[nodeIndex][sampleIndex]
                        )
                    )
                )
            )
            if collapsed == 0 then fail "所选对象没有可塌陷的动画层。"
            else
            (
                actionMan.executeAction 2053995757 "9"
                lblStatus.text=("已逐帧烘焙、塌陷并禁用 " + (collapsed as string) + " 个动画层")
            )

        )catch(fail ("塌陷动画层失败：" + (getCurrentException() as string)))
    )

    on ddlSmoothMode selected value do updateSmoothParameterState()
    on ddlSmoothAlgorithm selected value do updateSmoothParameterState()

    on btnSmooth pressed do if checkSelection() do
    (
        local mode=ddlSmoothMode.selection
        local algorithm=ddlSmoothAlgorithm.selection
        local selectedCurves=chkSelectedCurves.checked
        local amount=spSmooth.value*(1.0-spPreserve.value)
        local changes=0
        local errorText=""
        try
        (
            undo "平滑关键帧" on
            (
                for node in selectedNodes() do
                (
                    if algorithm == 2 then
                    (
                        if isBipedNode node then changes+=smoothReferenceBipedNode node mode amount
                        else changes+=smoothReferenceStandardNode node mode selectedCurves amount
                    )
                    else
                    (
                        if isBipedNode node then changes+=smoothBipedNode node mode amount
                        else changes+=smoothStandardNode node mode selectedCurves amount
                    )
                )
            )
        )
        catch(errorText=getCurrentException() as string)
        if errorText != "" then fail ("平滑失败：" + errorText)
        else if changes == 0 then
        (
            if mode == 2 then fail "选区未检测到连续抖动，未修改关键帧。"
            else if selectedCurves then fail "请在目标曲线上选择至少三个关键帧。"
            else fail "请在时间轴中选择至少三个关键帧。"
        )
        else
        (
            lblStatus.text=((if mode == 2 then "已去除抖动：" else "已平滑：") + (changes as string) + " 个关键帧")
        )
    )


)

fn AutoBoneS_GetAnimationToolsPos windowWidth windowHeight =
(
    local managedPos=undefined
    try(managedPos=AutoBoneS_GetAvailableToolPos windowWidth windowHeight)catch()
    if managedPos != undefined then return managedPos
    local result=undefined
    try
    (
        local mainPos=getDialogPos AutoBoneS_UI
        local mainSize=getDialogSize AutoBoneS_UI
        local maxPos=getMAXWindowPos()
        local maxSize=getMAXWindowSize()
        local gap=6
        local x=if (mainPos.x+mainSize.x/2) <= (maxPos.x+maxSize.x/2) then mainPos.x+mainSize.x+gap else mainPos.x-windowWidth-gap
        local y=mainPos.y
        x=amax maxPos.x (amin (maxPos.x+maxSize.x-windowWidth) x)
        y=amax maxPos.y (amin (maxPos.y+maxSize.y-windowHeight) y)
        result=[x,y]
    )
    catch()
    result
)

AutoBoneS_AnimationTools_Pos=AutoBoneS_GetAnimationToolsPos 300 340
try
(
    if AutoBoneS_AnimationTools_Pos == undefined then createDialog AutoBoneS_AnimationTools_UI width:300 height:340 style:#(#style_toolwindow,#style_sysmenu,#style_resizing)
    else createDialog AutoBoneS_AnimationTools_UI pos:AutoBoneS_AnimationTools_Pos width:300 height:340 style:#(#style_toolwindow,#style_sysmenu,#style_resizing)
    cui.registerDialogBar AutoBoneS_AnimationTools_UI minSize:[300,340] maxSize:[300,340] style:#(#cui_dock_left,#cui_dock_right,#cui_floatable,#cui_handles)
)
catch
(
    try(destroyDialog AutoBoneS_AnimationTools_UI)catch()
    if AutoBoneS_AnimationTools_Pos == undefined then createDialog AutoBoneS_AnimationTools_UI width:300 height:340 style:#(#style_toolwindow,#style_sysmenu)
    else createDialog AutoBoneS_AnimationTools_UI pos:AutoBoneS_AnimationTools_Pos width:300 height:340 style:#(#style_toolwindow,#style_sysmenu)
)
