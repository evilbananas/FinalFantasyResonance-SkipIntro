-- Empty the splash logo list so there is nothing to display
NotifyOnNewObject("/Script/mucha.CPP_WBP_SplashLayout", function(splash)
    splash.DiplayLogDA.LogoList:Empty()
end)

-- Demo only: hide the "thank you" screen as it's created, then confirm it like pressing F
NotifyOnNewObject("/Game/UI/DemoIntroduction/WBP_DemoIntroductionLayout.WBP_DemoIntroductionLayout_C", function(screen)
    screen:SetRenderOpacity(0.0)
    -- The game waits for this screen's animation, which can only be sped up once it's playing
    ExecuteInGameThreadAfterFrames(1, function()
        screen:SetPlaybackSpeed(screen.A_Display, 100.0)
    end)
end)

pcall(RegisterHook, "/Script/EnhancedUI.CPP_EU_WBP_Activatable:FinishedOpen", function(ctx)
    local screen = ctx:get()
    if screen:GetClass():GetFName():ToString() ~= "WBP_DemoIntroductionLayout_C" then return end
    -- Input is ignored on the frame the screen finishes opening, so confirm on the next frame
    ExecuteInGameThreadAfterFrames(1, function()
        screen:OnRequestClose()
        screen:InputDecide(0)
        -- Closing the screen plays the animation again at normal speed
        screen:SetPlaybackSpeed(screen.A_Display, 100.0)
    end)
end)

-- The game waits for its shaders before the title screen. Compiling them in bigger batches gets there sooner.
local BATCH_SIZE = "r.ShaderPipelineCache.BatchSize"
local BATCH_TIME = "r.ShaderPipelineCache.BatchTime"

local function setShaderBatches(context, size, time)
    local system = StaticFindObject("/Script/Engine.Default__KismetSystemLibrary")
    system:ExecuteConsoleCommand(context, BATCH_SIZE .. " " .. size, nil)
    system:ExecuteConsoleCommand(context, BATCH_TIME .. " " .. time, nil)
    -- The two settings are only read when the batch mode is set. Fast is the mode the game starts in.
    system:ExecuteConsoleCommand(context, "r.ShaderPipelineCache.SetBatchMode Fast", nil)
end

local normalSize, normalTime
local usedBigBatches = false

-- This runs on every level load, but only the first one counts
RegisterInitGameStatePostHook(function(context)
    if usedBigBatches then return end
    usedBigBatches = true
    local system = StaticFindObject("/Script/Engine.Default__KismetSystemLibrary")
    normalSize = system:GetConsoleVariableIntValue(BATCH_SIZE)
    normalTime = system:GetConsoleVariableFloatValue(BATCH_TIME)
    setShaderBatches(context:get(), 1000, 0)
end)

-- Put the normal shader settings back at the title screen
NotifyOnNewObject("/Game/UI/Title/WBP_TitleLayout.WBP_TitleLayout_C", function(title)
    ExecuteInGameThreadAfterFrames(1, function()
        if not normalSize or not title:IsValid() then return end
        setShaderBatches(title, normalSize, normalTime)
        normalSize = nil
    end)
end)
