local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local TweenService=game:GetService("TweenService")
local LocalPlayer=Players.LocalPlayer
local PlayerGui=LocalPlayer:WaitForChild("PlayerGui")
local isMenuOpen,currentPage,isPlayerTransparent,isAntibanActive,selectedPlayerToKick,selectedPlayerToKill,selectedPlayerToTp=false,1,false,false,nil,nil,nil
local mockPlayers={'Player1','Player2','Player3','Player4','Player5','Player6'}
local MENU_SIZE=UDim2.new(0,500,0,500)
local function createUIObject(class,parent,properties)
    local obj=Instance.new(class)
    for prop,value in pairs(properties) do obj[prop]=value end
    obj.Parent=parent
    return obj
end
local screenGui=createUIObject("ScreenGui",PlayerGui,{Name="MenuScreenGui"})
local openButton=createUIObject("TextButton",screenGui,{Name="OpenButton",Text="Abrir Menu",Size=UDim2.new(0.1,0,0.05,0),Position=UDim2.new(0.5,-50,0.5,-15),BackgroundColor3=Color3.fromRGB(29,131,237),TextColor3=Color3.fromRGB(255,255,255),Font=Enum.Font.SourceSansBold,TextSize=16,BorderSizePixel=0,CornerRadius=UDim.new(0,8),Visible=true})
local menuFrame=createUIObject("Frame",screenGui,{Name="MenuFrame",Size=MENU_SIZE,Position=UDim2.new(0.5,-MENU_SIZE.X.Offset/2,0.5,-MENU_SIZE.Y.Offset/2),BackgroundColor3=Color3.fromRGB(45,45,45),BorderSizePixel=0,CornerRadius=UDim.new(0,16),Visible=false})
local buttonsFrame=createUIObject("Frame",menuFrame,{Name="ButtonsFrame",Size=UDim2.new(1,-20,1,-80),Position=UDim2.new(0,10,0,70),BackgroundColor3=Color3.fromRGB(45,45,45),BorderSizePixel=0})
local gridLayout=createUIObject("UIGridLayout",buttonsFrame,{CellSize=UDim2.new(0,80,0,50),CellPadding=UDim2.new(0,8,0,8),HorizontalAlignment=Enum.HorizontalAlignment.Center,VerticalAlignment=Enum.VerticalAlignment.Top,FillDirection=Enum.FillDirection.Horizontal})
local menuTitle=createUIObject("TextLabel",menuFrame,{Name="MenuTitle",Text="Menu de Scripts - Página 1",Size=UDim2.new(1,-50,0,30),Position=UDim2.new(0,25,0,15),BackgroundColor3=Color3.fromRGB(45,45,45),TextColor3=Color3.fromRGB(255,255,255),Font=Enum.Font.SourceSansBold,TextSize=24,TextXAlignment=Enum.TextXAlignment.Left})
local closeButton=createUIObject("TextButton",menuFrame,{Name="CloseButton",Text="X",Size=UDim2.new(0,30,0,30),Position=UDim2.new(1,-40,0,15),BackgroundColor3=Color3.fromRGB(60,60,60),TextColor3=Color3.fromRGB(255,255,255),Font=Enum.Font.SourceSansBold,TextSize=20,BorderSizePixel=0,CornerRadius=UDim.new(0.5,0)})
local function createButtons(page)
    for _,child in ipairs(buttonsFrame:GetChildren()) do if child.Name~="UIGridLayout" then child:Destroy() end end
    local startButton=(page-1)*25+1
    for i=1,25 do
        local buttonNumber=startButton+i-1
        local buttonText="Botão "..buttonNumber
        if buttonNumber==1 then buttonText="Invisível" elseif buttonNumber==2 then buttonText="Normal" elseif buttonNumber==3 then buttonText="SKY Dog" elseif buttonNumber==4 then buttonText="Fly" elseif buttonNumber==5 then buttonText="Kick" elseif buttonNumber==7 then buttonText="Kill" elseif buttonNumber==8 then buttonText="TP" elseif buttonNumber==6 then continue end
        local button=createUIObject("TextButton",buttonsFrame,{Name="Button_"..buttonNumber,Text=buttonText,Size=UDim2.new(0,80,0,50),BackgroundColor3=Color3.fromRGB(60,60,60),TextColor3=Color3.fromRGB(255,255,255),Font=Enum.Font.SourceSansBold,TextSize=14,BorderSizePixel=0,CornerRadius=UDim.new(0,8)})
        button.MouseButton1Click:Connect(function() handleButtonClick(buttonNumber) end)
    end
    local antibanButtonFrame=createUIObject("Frame",buttonsFrame,{Name="AntibanButtonFrame",Size=UDim2.new(0,80,0,50),BackgroundColor3=Color3.fromRGB(60,60,60),BorderSizePixel=0,CornerRadius=UDim.new(0,8)})
    local antibanLabel=createUIObject("TextLabel",antibanButtonFrame,{Name="Label",Text="Antiban",Size=UDim2.new(1,0,0.5,0),Position=UDim2.new(0,0,0,0),BackgroundColor3=Color3.fromRGB(60,60,60),TextColor3=Color3.fromRGB(255,255,255),Font=Enum.Font.SourceSansBold,TextSize=14,BorderSizePixel=0})
    local antibanToggle=createUIObject("TextButton",antibanButtonFrame,{Name="Toggle",Text="",Size=UDim2.new(0,40,0,20),Position=UDim2.new(0.5,-20,0.5,0),BackgroundColor3=Color3.fromRGB(40,40,40),BorderSizePixel=0,CornerRadius=UDim.new(0.5,0)})
    antibanToggle.MouseButton1Click:Connect(function() handleButtonClick(6) end)
    local function updateAntibanToggle()
        local color=isAntibanActive and Color3.fromRGB(40,200,40) or Color3.fromRGB(40,40,40)
        local position=isAntibanActive and UDim2.new(1,-20,0,0) or UDim2.new(0,0,0,0)
        TweenService:Create(antibanToggle,TweenInfo.new(0.2),{BackgroundColor3=color}):Play()
        TweenService:Create(antibanToggle.Parent.Toggle,TweenInfo.new(0.2),{Position=position}):Play()
    end
    antibanButtonFrame.MouseButton1Click:Connect(function() handleButtonClick(6) end)
end
local function createModal(name,titleText)
    local modalFrame=createUIObject("Frame",screenGui,{Name=name,Size=UDim2.new(0,300,0,400),Position=UDim2.new(0.5,-150,0.5,-200),BackgroundColor3=Color3.fromRGB(45,45,45),BorderSizePixel=0,CornerRadius=UDim.new(0,16),Visible=false})
    local modalTitle=createUIObject("TextLabel",modalFrame,{Name="Title",Text=titleText,Size=UDim2.new(1,0,0,40),Position=UDim2.new(0,0,0,0),BackgroundColor3=Color3.fromRGB(60,60,60),TextColor3=Color3.fromRGB(255,255,255),Font=Enum.Font.SourceSansBold,TextSize=20,BorderSizePixel=0})
    local playersListFrame=createUIObject("Frame",modalFrame,{Name="PlayersList",Size=UDim2.new(1,-20,1,-100),Position=UDim2.new(0,10,0,50),BackgroundColor3=Color3.fromRGB(45,45,45),BorderSizePixel=0})
    local listLayout=createUIObject("UIListLayout",playersListFrame,{Padding=UDim.new(0,5)})
    local function populatePlayersList(onClickCallback)
        for _,child in ipairs(playersListFrame:GetChildren()) do if child.Name~="UIListLayout" then child:Destroy() end end
        for _,playerName in ipairs(mockPlayers) do
            local playerButton=createUIObject("TextButton",playersListFrame,{Name=playerName,Text=playerName,Size=UDim2.new(1,0,0,30),BackgroundColor3=Color3.fromRGB(60,60,60),TextColor3=Color3.fromRGB(255,255,255),Font=Enum.Font.SourceSans,TextSize=14,BorderSizePixel=0,CornerRadius=UDim.new(0,8)})
            playerButton.MouseButton1Click:Connect(function() onClickCallback(playerName) end)
        end
    end
    local actionButton=createUIObject("TextButton",modalFrame,{Name="ActionButton",Text="Ação",Size=UDim2.new(0.5,-15,0,40),Position=UDim2.new(0,10,1,-50),BackgroundColor3=Color3.fromRGB(200,40,40),TextColor3=Color3.fromRGB(255,255,255),Font=Enum.Font.SourceSansBold,TextSize=16,BorderSizePixel=0,CornerRadius=UDim.new(0,8),AutoButtonColor=false})
    local cancelButton=createUIObject("TextButton",modalFrame,{Name="CancelButton",Text="Cancelar",Size=UDim2.new(0.5,-15,0,40),Position=UDim2.new(0.5,5,1,-50),BackgroundColor3=Color3.fromRGB(60,60,60),TextColor3=Color3.fromRGB(255,255,255),Font=Enum.Font.SourceSansBold,TextSize=16,BorderSizePixel=0,CornerRadius=UDim.new(0,8)})
    cancelButton.MouseButton1Click:Connect(function() modalFrame.Visible=false; selectedPlayerToKick,selectedPlayerToKill,selectedPlayerToTp=nil,nil,nil end)
    return modalFrame,playersListFrame,actionButton,cancelButton
end
local kickModal,kickPlayersList,kickActionButton=createModal("KickModal","Escolher Jogador para Kickar")
local killModal,killPlayersList,killActionButton=createModal("KillModal","Escolher Jogador para Matar")
local tpModal,tpPlayersList,tpActionButton=createModal("TpModal","Escolher Jogador para Teleportar")
kickActionButton.Text="Kick"
kickActionButton.MouseButton1Click:Connect(function() if selectedPlayerToKick then print("Kickando jogador: "..selectedPlayerToKick); kickModal.Visible=false; selectedPlayerToKick=nil end end)
killActionButton.Text="Kill"
killActionButton.MouseButton1Click:Connect(function() if selectedPlayerToKill then print("Matando jogador: "..selectedPlayerToKill); killModal.Visible=false; selectedPlayerToKill=nil end end)
tpActionButton.Text="TP"
tpActionButton.MouseButton1Click:Connect(function() if selectedPlayerToTp then print("Teletransportando para o jogador: "..selectedPlayerToTp); tpModal.Visible=false; selectedPlayerToTp=nil end end)
local function updatePlayerSelection(playerName,modalPlayersList)
    for _,child in ipairs(modalPlayersList:GetChildren()) do
        if child:IsA("TextButton") then
            if child.Text==playerName then child.BackgroundColor3=Color3.fromRGB(200,40,40) else child.BackgroundColor3=Color3.fromRGB(60,60,60) end
        end
    end
end
local function handleButtonClick(buttonNumber)
    if buttonNumber==1 then isPlayerTransparent=not isPlayerTransparent; print("Invisibilidade "..(isPlayerTransparent and "ativada" or "desativada"))
    elseif buttonNumber==2 then print("Botão 'Normal' clicado!")
    elseif buttonNumber==3 then print("Botão 'SKY Dog' clicado!")
    elseif buttonNumber==4 then print("Botão 'Fly' clicado!")
    elseif buttonNumber==5 then kickModal.Visible=true; updatePlayerSelection(nil,kickPlayersList)
    elseif buttonNumber==6 then isAntibanActive=not isAntibanActive; print("Antiban "..(isAntibanActive and "ativado" or "desativado"))
    elseif buttonNumber==7 then killModal.Visible=true; updatePlayerSelection(nil,killPlayersList)
    elseif buttonNumber==8 then tpModal.Visible=true; updatePlayerSelection(nil,tpPlayersList)
    end
end
openButton.MouseButton1Click:Connect(function() menuFrame.Visible=true; openButton.Visible=false; createButtons(currentPage) end)
closeButton.MouseButton1Click:Connect(function() menuFrame.Visible=false; openButton.Visible=true end)
local page1Button=createUIObject("TextButton",menuFrame,{Name="Page1Button",Text="Página 1",Size=UDim2.new(0,80,0,30),Position=UDim2.new(0.5,-85,0,45),BackgroundColor3=Color3.fromRGB(29,131,237),TextColor3=Color3.fromRGB(255,255,255),Font=Enum.Font.SourceSansBold,TextSize=14,BorderSizePixel=0,CornerRadius=UDim.new(0,8)})
local page2Button=createUIObject("TextButton",menuFrame,{Name="Page2Button",Text="Página 2",Size=UDim2.new(0,80,0,30),Position=UDim2.new(0.5,5,0,45),BackgroundColor3=Color3.fromRGB(60,60,60),TextColor3=Color3.fromRGB(255,255,255),Font=Enum.Font.SourceSansBold,TextSize=14,BorderSizePixel=0,CornerRadius=UDim.new(0,8)})
page1Button.MouseButton1Click:Connect(function() currentPage=1; menuTitle.Text="Menu de Scripts - Página 1"; createButtons(currentPage) end)
page2Button.MouseButton1Click:Connect(function() currentPage=2; menuTitle.Text="Menu de Scripts - Página 2"; createButtons(currentPage) end)
print("Script de menu carregado.")
