# BRAINROT TYCOON - stage 3 graybox: one plot.
# The plot geometry is built at runtime around this device (Scene Graph entities), so later stages can stamp out
# 6 plots from the same layout. Loop: portal -> conveyor -> buy at the booth -> pedestal -> income -> piggy bank.

using { /Fortnite.com/Devices }
using { /Fortnite.com/Characters }
using { /Fortnite.com/UI }
using { /Verse.org/Simulation }
using { /Verse.org/Random }
using { /Verse.org/Colors }
using { /Verse.org/SceneGraph }
using { /Verse.org/SceneGraph/KeyframedMovement }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /UnrealEngine.com/Temporary/UI }

# ---------- texts ----------
BtMsg<localizes>(S:string):message = "{S}"
BtPlotOwnerMsg<localizes>(Who:agent):message = "{Who}'S PLOT"

# ---------- colors ----------
BtGold:color = color{R := 1.0, G := 0.8, B := 0.1}
BtWhite:color = color{R := 1.0, G := 1.0, B := 1.0}
BtBlack:color = color{R := 0.0, G := 0.0, B := 0.0}
BtGreen:color = color{R := 0.45, G := 1.0, B := 0.35}
BtRed:color = color{R := 1.0, G := 0.3, B := 0.25}

# Brainrot, upgrade and rebirth tables live in brainrot_data.verse (generated from data/*.json).

GetRarity(Index:int):bt_rarity =
    if (R := BtRarities[Index]) then R else bt_rarity{Name := "?", Tint := BtWhite, Size := 80.0}

# ---------- number formatting: 999 / 1.2K / 34.5M / 678B ----------
FormatNum(V:float):string =
    if (V < 1000.0):
        if (I := Floor[V]) then ToString(I) else "0"
    else:
        Suffixes : []string = array{"K", "M", "B", "T", "Qa", "Qi", "Sx"}
        var Value : float = V / 1000.0
        var Index : int = 0
        loop:
            if (Value < 1000.0 or Index >= Suffixes.Length - 1):
                break
            set Value = Value / 1000.0
            set Index += 1
        Suffix := if (S := Suffixes[Index]) then S else ""
        # Work in whole tenths (+epsilon) so 1.2 does not show as 1.1 because of binary floats.
        Tenths := if (T := Floor[Value * 10.0 + 0.001]) then T else 0
        Whole := if (W := Floor[(Tenths * 1.0) / 10.0 + 0.001]) then W else 0
        if (Whole >= 100):
            ToString(Whole) + Suffix
        else:
            ToString(Whole) + "." + ToString(Tenths - Whole * 10) + Suffix

# ---------- HUD helpers ----------
MakeText(Size:float, InColor:color):text_block =
    text_block:
        DefaultTextColor := InColor
        DefaultTextSize := Size
        DefaultJustification := text_justification.Center
        DefaultShadowOffset := option{vector2{X := 3.0, Y := 3.0}}
        DefaultShadowColor := BtBlack
        DefaultShadowOpacity := 0.9

PointSlot(W:widget, AnchorX:float, AnchorY:float, X:float, Y:float):canvas_slot =
    canvas_slot:
        Widget := W
        Anchors := anchors{Minimum := vector2{X := AnchorX, Y := AnchorY}, Maximum := vector2{X := AnchorX, Y := AnchorY}}
        Offsets := margin{Left := X, Top := Y, Right := 0.0, Bottom := 0.0}
        SizeToContent := true
        Alignment := vector2{X := 0.5, Y := 0.5}

bt_hud := class:
    Root : canvas
    CashText : text_block
    IncomeText : text_block
    BankText : text_block
    OfferTitle : text_block
    OfferName : text_block
    OfferInfo : text_block
    FlashText : text_block
    var FlashVersion : int = 0

    ShowOffer(Def:bt_brainrot_def):void =
        Rarity := GetRarity(Def.Rarity)
        OfferTitle.SetText(BtMsg("ON THE CONVEYOR  -  PRESS [E] AT THE BOOTH"))
        OfferName.SetText(BtMsg(Def.Name))
        OfferName.SetTextColor(Rarity.Tint)
        OfferInfo.SetText(BtMsg(Rarity.Name + "   |   ${FormatNum(Def.Price)}   |   +${FormatNum(Def.Income)}/s"))
        OfferTitle.SetVisibility(widget_visibility.Visible)
        OfferName.SetVisibility(widget_visibility.Visible)
        OfferInfo.SetVisibility(widget_visibility.Visible)

    HideOffer():void =
        OfferTitle.SetVisibility(widget_visibility.Collapsed)
        OfferName.SetVisibility(widget_visibility.Collapsed)
        OfferInfo.SetVisibility(widget_visibility.Collapsed)

    Flash(Text:string, InColor:color, Seconds:float)<suspends>:void =
        set FlashVersion += 1
        MyVersion := FlashVersion
        FlashText.SetText(BtMsg(Text))
        FlashText.SetTextColor(InColor)
        FlashText.SetVisibility(widget_visibility.Visible)
        Sleep(Seconds)
        if (FlashVersion = MyVersion):
            FlashText.SetVisibility(widget_visibility.Collapsed)

MakeBtHud():bt_hud =
    Hud := bt_hud:
        Root := canvas{}
        CashText := MakeText(64.0, BtGold)
        IncomeText := MakeText(30.0, BtGreen)
        BankText := MakeText(26.0, BtWhite)
        OfferTitle := MakeText(22.0, BtWhite)
        OfferName := MakeText(52.0, BtWhite)
        OfferInfo := MakeText(28.0, BtWhite)
        FlashText := MakeText(56.0, BtWhite)
    Hud.Root.AddWidget(PointSlot(Hud.CashText, 0.5, 0.0, 0.0, 70.0))
    Hud.Root.AddWidget(PointSlot(Hud.IncomeText, 0.5, 0.0, 0.0, 122.0))
    Hud.Root.AddWidget(PointSlot(Hud.BankText, 0.5, 0.0, 0.0, 162.0))
    Hud.Root.AddWidget(PointSlot(Hud.OfferTitle, 0.5, 1.0, 0.0, -250.0))
    Hud.Root.AddWidget(PointSlot(Hud.OfferName, 0.5, 1.0, 0.0, -205.0))
    Hud.Root.AddWidget(PointSlot(Hud.OfferInfo, 0.5, 1.0, 0.0, -158.0))
    Hud.Root.AddWidget(PointSlot(Hud.FlashText, 0.5, 0.35, 0.0, 0.0))
    Hud.HideOffer()
    Hud.FlashText.SetVisibility(widget_visibility.Collapsed)
    Hud

# ---------- Scene Graph entity types ----------
bt_part_entity<public> := class<concrete>(entity){}
# Root of one plot (or of the hub, Key = -1); found again by Key after a round restart so parts never stack.
bt_plot_root<public> := class<concrete>(entity):
    var Key : int = 0

# Which players already own a plot this round (shared by all tycoon_manager devices).
bt_registry := class:
    # PlotIndex -> owner. Each device clears its own entry on OnBegin, so a round restart never leaves stale claims.
    var Owners : [int]player = map{}

    HasPlot(Player:player)<transacts>:logic =
        Found := for (Key -> Owner : Owners, Owner = Player):
            Key
        if (Found.Length > 0) then true else false

    Release(PlotIndex:int)<transacts>:void =
        var Kept : [int]player = map{}
        for (Key -> Owner : Owners, Key <> PlotIndex):
            if (set Kept[Key] = Owner) {}
        set Owners = Kept

var BtRegistries : weak_map(session, bt_registry) = map{}

GetBtRegistry()<transacts>:bt_registry =
    if (Existing := BtRegistries[GetSession()]):
        Existing
    else:
        Created := bt_registry{}
        if (set BtRegistries[GetSession()] = Created) {}
        Created
bt_brainrot_entity<public> := class<concrete>(entity){}

# Material ids for plot parts.
BtMatGrass:int = 0
BtMatDark:int = 1
BtMatWhite:int = 2
BtMatPortal:int = 3
BtMatGold:int = 4
BtMatWood:int = 5
BtMatRarity:int = 10   # + rarity index

SetBoxMat(Mesh:BT.Graybox.SM_GB_Box, Id:int):void =
    case (Id):
        0 => set Mesh.M_Body = BT.Graybox.MI_GB_Grass{}
        1 => set Mesh.M_Body = BT.Graybox.MI_GB_Dark{}
        2 => set Mesh.M_Body = BT.Graybox.MI_GB_White{}
        3 => set Mesh.M_Body = BT.Graybox.MI_GB_Portal{}
        4 => set Mesh.M_Body = BT.Graybox.MI_GB_Gold{}
        5 => set Mesh.M_Body = BT.Graybox.MI_GB_Wood{}
        10 => set Mesh.M_Body = BT.Graybox.MI_GB_Common{}
        11 => set Mesh.M_Body = BT.Graybox.MI_GB_Rare{}
        12 => set Mesh.M_Body = BT.Graybox.MI_GB_Epic{}
        13 => set Mesh.M_Body = BT.Graybox.MI_GB_Legendary{}
        14 => set Mesh.M_Body = BT.Graybox.MI_GB_Mythic{}
        15 => set Mesh.M_Body = BT.Graybox.MI_GB_Secret{}
        _ => set Mesh.M_Body = BT.Graybox.MI_GB_White{}

SetCylinderMat(Mesh:BT.Graybox.SM_GB_Cylinder, Id:int):void =
    case (Id):
        0 => set Mesh.M_Body = BT.Graybox.MI_GB_Grass{}
        1 => set Mesh.M_Body = BT.Graybox.MI_GB_Dark{}
        3 => set Mesh.M_Body = BT.Graybox.MI_GB_Portal{}
        4 => set Mesh.M_Body = BT.Graybox.MI_GB_Gold{}
        5 => set Mesh.M_Body = BT.Graybox.MI_GB_Wood{}
        _ => set Mesh.M_Body = BT.Graybox.MI_GB_White{}

MakeXform(Pos:vector3, Rot:rotation, Size:vector3):transform =
    transform{Translation := Pos, Rotation := Rot, Scale := Size * 0.01}

# ---------- runtime state ----------
bt_offer := class<unique>:
    Def : bt_brainrot_def
    Visual : entity
    var Sold : logic = false
    SoldEvent : event() = event(){}

bt_owned := class:
    Def : bt_brainrot_def
    Visual : entity
    Tier : int = 0
    Mutation : int = 0

tycoon_manager := class(creative_device):

    # Interact button at the booth in front of the conveyor (buys the brainrot waiting there).
    @editable BuyButton : button_device = button_device{}
    # Trigger on the piggy bank pad (collects the accumulated cash).
    @editable CollectTrigger : trigger_device = trigger_device{}
    # Sign above the plot gate (shows the owner's name).
    @editable OwnerSign : billboard_device = billboard_device{}
    # Unique per plot (0..5). Exactly one plot builds the shared hub.
    @editable PlotIndex : int = 0
    @editable BuildHub : logic = false
    # Hub centre in world space (the plots face it).
    @editable HubCenter : vector3 = vector3{}
    @editable HubRadius : float = 3000.0
    @editable StartCash : float = 60.0
    @editable PortalInterval : float = 4.0
    @editable TravelSeconds : float = 3.0
    @editable BoothSeconds : float = 3.5
    # Testing aid: multiplies all income (keep 1.0 for real play).
    @editable IncomeMultiplier : float = 1.0
    # Offline income is paid for at most this many hours away.
    @editable OfflineCapHours : float = 8.0
    # Testing aid: wipe the owner's save when they join (keep false for real play).
    @editable ResetSaveOnJoin : logic = false
    # Testing aid: a brand-new save starts with this many random brainrots on the pedestals (keep 0 for real play).
    @editable DevStarterBrainrots : int = 0

    # Layout (cm, relative to this device; the plot floor top is at +20).
    FloorTop : float = 20.0
    ConveyorX : float = 1000.0
    ConveyorStartY : float = -1150.0
    BoothY : float = 0.0
    ConveyorEndY : float = 1250.0
    BeltTop : float = 50.0
    PedestalTop : float = 80.0
    PedestalRowsX : []float = array{-100.0, -550.0}
    PedestalColsY : []float = array{-900.0, -450.0, 0.0, 450.0, 900.0}

    var Origin : vector3 = vector3{}
    var PlotRot : rotation = IdentityRotation()
    var PlotRoot : ?entity = false
    var MaybeOwner : ?player = false
    var Hud : ?bt_hud = false
    var Cash : float = 0.0
    var Bank : float = 0.0
    var RunEarned : float = 0.0
    var LifetimeEarned : float = 0.0
    var Slots : []?bt_owned = array{}
    var CurrentOffer : ?bt_offer = false

    OnBegin<override>()<suspends>:void =
        set Origin = GetTransform().Translation
        set PlotRot = GetTransform().Rotation
        GetBtRegistry().Release(PlotIndex)
        ResetSlots()
        BuildPlot()
        if (BuildHub?):
            BuildHubArea()
        UpdateSign()
        BuyButton.InteractedWithEvent.Subscribe(OnBuyPressed)
        BuyButton.SetInteractionText(BtMsg("Waiting for a brainrot..."))
        BuyButton.Disable()
        CollectTrigger.SetMaxTriggerCount(0)
        CollectTrigger.SetResetDelay(0.0)
        CollectTrigger.TriggeredEvent.Subscribe(OnCollectTriggered)
        GetPlayspace().PlayerAddedEvent().Subscribe(OnPlayerAdded)
        GetPlayspace().PlayerRemovedEvent().Subscribe(OnPlayerRemoved)
        for (Player : GetPlayspace().GetPlayers()):
            OnPlayerAdded(Player)
        Print("BT: plot {PlotIndex} ready, {Slots.Length} pedestals")
        spawn{IncomeLoop()}
        PortalLoop()

    # ---------- owner ----------

    ToWorld(Local:vector3)<transacts>:vector3 = Origin + PlotRot.RotateVector(Local)

    OnPlayerAdded(Player:player):void =
        Registry := GetBtRegistry()
        if (not MaybeOwner?, not Registry.HasPlot(Player)?, set Registry.Owners[PlotIndex] = Player):
            set MaybeOwner = option{Player}
            UpdateSign()
            spawn{SendOwnerHome(Player)}
            if (PlayerUI := GetPlayerUI[Player]):
                NewHud := MakeBtHud()
                PlayerUI.AddWidget(NewHud.Root, player_ui_slot{InputMode := ui_input_mode.None})
                set Hud = option{NewHud}
            LoadSave(Player)
            UpdateHud()
            # An offer may already be waiting at the booth.
            if (Offer := CurrentOffer?, not Offer.Sold?):
                BuyButton.SetInteractionText(BtMsg("Buy {Offer.Def.Name} - ${FormatNum(Offer.Def.Price)}"))
                BuyButton.Enable()
                if (H := Hud?):
                    H.ShowOffer(Offer.Def)
            Print("BT: plot {PlotIndex} owner assigned")

    OnPlayerRemoved(Player:player):void =
        if (Owner := MaybeOwner?, Owner = Player):
            # PlayerRemovedEvent: IsActive may already fail, so save without that check.
            SaveFor(Owner)
            GetBtRegistry().Release(PlotIndex)
            set MaybeOwner = false
            set Hud = false
            UpdateSign()
            BuyButton.SetInteractionText(BtMsg("Waiting for a brainrot..."))
            BuyButton.Disable()
            for (Index -> Slot : Slots, Owned := Slot?):
                Owned.Visual.RemoveFromParent()
            ResetSlots()
            # A player still waiting for a plot (more players than plots) takes this one.
            for (Other : GetPlayspace().GetPlayers(), Other <> Player, not MaybeOwner?):
                OnPlayerAdded(Other)

    UpdateSign():void =
        if (Owner := MaybeOwner?):
            OwnerSign.SetText(BtPlotOwnerMsg(Owner))
        else:
            OwnerSign.SetText(BtMsg("FREE PLOT - WALK IN TO CLAIM"))

    # Teleports the new owner to their plot entrance once their character exists.
    SendOwnerHome(Player:player)<suspends>:void =
        for (Attempt := 1..40):
            if (Character := Player.GetFortCharacter[]):
                Sleep(0.5)
                if (Character.TeleportTo[ToWorld(vector3{X := -900.0, Y := -650.0, Z := FloorTop + 120.0}), PlotRot]):
                    return
            Sleep(0.25)
        Print("BT: WARNING - could not teleport the owner of plot {PlotIndex}")

    ResetSlots():void =
        EmptySlot : ?bt_owned = false
        var NewSlots : []?bt_owned = array{}
        for (X : PedestalRowsX, Y : PedestalColsY):
            set NewSlots += array{EmptySlot}
        set Slots = NewSlots

    # ---------- save / load ----------

    EncodeSlots():[]int =
        for (Slot : Slots):
            if (Owned := Slot?) then EncodeOwned(Owned.Def.Id, Owned.Tier, Owned.Mutation) else 0

    # Writes the owner's progress (called after every purchase/collect and every 10 s).
    SaveNow():void =
        if (Player := MaybeOwner?, Player.IsActive[]):
            SaveFor(Player)

    SaveFor(Player:player):void =
            Old := if (Existing := BtSaves[Player]) then Existing else bt_save{}
            CurCash := Cash
            CurBank := Bank
            CurRun := RunEarned
            CurLife := LifetimeEarned
            # Never drop saved brainrots we could not restore (unknown id, or beyond the current pedestal count).
            var CurOwned : []int = EncodeSlots()
            for (Index -> Code : Old.Owned, Code > 0, not FindDef(DecodeId(Code))?):
                if (Index < CurOwned.Length, CurOwned[Index] = 0, set CurOwned[Index] = Code) {}
            for (Index -> Code : Old.Owned, Index >= CurOwned.Length):
                set CurOwned += array{Code}
            Now := GetSecondsSinceEpoch()
            NewSave := bt_save:
                Version := BtCurrentSaveVersion
                Cash := CurCash
                Bank := CurBank
                RunEarned := CurRun
                LifetimeEarned := CurLife
                Owned := CurOwned
                Upgrades := Old.Upgrades
                Rebirths := Old.Rebirths
                DexBits := Old.DexBits
                LastSeen := Now
                DailyStreak := Old.DailyStreak
                LastDaily := Old.LastDaily
                QuestState := Old.QuestState
                Settings := Old.Settings
            if (set BtSaves[Player] = NewSave) {}

    # Restores cash and pedestals, then pays offline income into the piggy bank.
    LoadSave(Player:player):void =
        set Cash = StartCash
        set Bank = 0.0
        set RunEarned = 0.0
        set LifetimeEarned = 0.0
        if (ResetSaveOnJoin?):
            if (set BtSaves[Player] = bt_save{}) {}
            Print("BT: save wiped (ResetSaveOnJoin)")
        if (Save := BtSaves[Player], Save.LastSeen > 0.0):
            set Cash = Save.Cash
            set Bank = Save.Bank
            set RunEarned = Save.RunEarned
            set LifetimeEarned = Save.LifetimeEarned
            var Restored : int = 0
            for (Index -> Code : Save.Owned, Code > 0, Index < Slots.Length):
                if (Def := FindDef(DecodeId(Code))?):
                    Visual := SpawnBrainrotVisual(Def, SlotPosition(Index))
                    Owned := bt_owned{Def := Def, Visual := Visual, Tier := DecodeTier(Code), Mutation := DecodeMutation(Code)}
                    if (set Slots[Index] = option{Owned}):
                        set Restored += 1
            Away := GetSecondsSinceEpoch() - Save.LastSeen
            Capped := Clamp(Away, 0.0, OfflineCapHours * 3600.0)
            Earned := TotalIncome() * Capped
            Print("BT: save loaded - {Restored} brainrots, away {FormatDuration(Away)}, offline +{FormatNum(Earned)}")
            if (Earned >= 1.0 and Away >= 30.0):
                set Bank += Earned
                if (H := Hud?):
                    spawn{H.Flash("WELCOME BACK! +${FormatNum(Earned)} in {FormatDuration(Capped)}", BtGold, 5.0)}
        else:
            Print("BT: new player - fresh save")
            for (Index -> Slot : Slots, Index < DevStarterBrainrots):
                Def := RollBrainrot()
                Visual := SpawnBrainrotVisual(Def, SlotPosition(Index))
                if (set Slots[Index] = option{bt_owned{Def := Def, Visual := Visual}}) {}
        SaveNow()

    IsOwner(Agent:agent)<transacts><decides>:void =
        Owner := MaybeOwner?
        Player := player[Agent]
        Owner = Player

    # ---------- economy ----------

    TotalIncome():float =
        var Sum : float = 0.0
        for (Slot : Slots, Owned := Slot?):
            set Sum += Owned.Def.Income
        Sum * IncomeMultiplier

    IncomeLoop()<suspends>:void =
        var Ticks : int = 0
        loop:
            Sleep(0.25)
            if (MaybeOwner?):
                set Bank += TotalIncome() * 0.25
            UpdateHud()
            set Ticks += 1
            if (Ticks >= 40):
                set Ticks = 0
                SaveNow()

    UpdateHud():void =
        if (H := Hud?):
            H.CashText.SetText(BtMsg("${FormatNum(Cash)}"))
            H.IncomeText.SetText(BtMsg("+${FormatNum(TotalIncome())}/s"))
            H.BankText.SetText(BtMsg("PIGGY BANK: ${FormatNum(Bank)}  -  step on the gold pad"))

    FlashOwner(Text:string, InColor:color):void =
        if (H := Hud?):
            spawn{H.Flash(Text, InColor, 1.6)}

    OnCollectTriggered(MaybeAgent:?agent):void =
        if (Agent := MaybeAgent?, IsOwner[Agent]):
            if (Bank >= 1.0):
                Amount := Bank
                set Cash += Amount
                set Bank = 0.0
                set RunEarned += Amount
                set LifetimeEarned += Amount
                FlashOwner("+${FormatNum(Amount)}", BtGold)
                UpdateHud()
                SaveNow()

    FirstFreeSlot()<transacts>:?int =
        for (Index -> Slot : Slots, not Slot?):
            return option{Index}
        false

    SlotPosition(Index:int):vector3 =
        Rows := PedestalRowsX.Length
        Cols := PedestalColsY.Length
        Row := if (Q := Floor[(Index * 1.0) / (Cols * 1.0)]) then Q else 0
        Col := Index - Row * Cols
        X := if (V := PedestalRowsX[Row]) then V else 0.0
        Y := if (V := PedestalColsY[Col]) then V else 0.0
        ToWorld(vector3{X := X, Y := Y, Z := PedestalTop})

    OnBuyPressed(Agent:agent):void =
        if (not IsOwner[Agent]):
            return
        if (Offer := CurrentOffer?, not Offer.Sold?):
            if (Cash < Offer.Def.Price):
                FlashOwner("NOT ENOUGH CASH", BtRed)
                return
            if (SlotIndex := FirstFreeSlot()?):
                set Cash -= Offer.Def.Price
                set Offer.Sold = true
                set CurrentOffer = false
                if (set Slots[SlotIndex] = option{bt_owned{Def := Offer.Def, Visual := Offer.Visual}}) {}
                BuyButton.SetInteractionText(BtMsg("Waiting for a brainrot..."))
                BuyButton.Disable()
                Offer.SoldEvent.Signal()
                FlashOwner("{Offer.Def.Name}!", GetRarity(Offer.Def.Rarity).Tint)
                spawn{MoveBetween(Offer.Visual, BoothPos(), SlotPosition(SlotIndex), 0.9)}
                UpdateHud()
                SaveNow()
            else:
                FlashOwner("ALL PEDESTALS ARE FULL", BtRed)

    # ---------- portal + conveyor ----------

    ConveyorPos(Y:float):vector3 = ToWorld(vector3{X := ConveyorX, Y := Y, Z := BeltTop})
    BoothPos():vector3 = ConveyorPos(BoothY)

    RollBrainrot():bt_brainrot_def =
        var Total : float = 0.0
        for (Def : BtBrainrots):
            set Total += Def.Weight
        Roll := GetRandomFloat(0.0, Total)
        var Acc : float = 0.0
        for (Def : BtBrainrots):
            set Acc += Def.Weight
            if (Roll <= Acc):
                return Def
        BtDefaultDef

    PortalLoop()<suspends>:void =
        loop:
            if (MaybeOwner?):
                Def := RollBrainrot()
                spawn{RunConveyor(Def)}
                Sleep(PortalInterval)
            else:
                Sleep(1.0)

    RunConveyor(Def:bt_brainrot_def)<suspends>:void =
        Visual := SpawnBrainrotVisual(Def, ConveyorPos(ConveyorStartY))
        MoveBetween(Visual, ConveyorPos(ConveyorStartY), BoothPos(), TravelSeconds)
        Offer := bt_offer{Def := Def, Visual := Visual}
        set CurrentOffer = option{Offer}
        if (MaybeOwner?):
            BuyButton.SetInteractionText(BtMsg("Buy {Def.Name} - ${FormatNum(Def.Price)}"))
            BuyButton.Enable()
        if (H := Hud?):
            H.ShowOffer(Def)
        # Never wait longer than the portal interval, so two offers cannot share the booth.
        race:
            Sleep(Min(BoothSeconds, PortalInterval - 0.5))
            Offer.SoldEvent.Await()
        if (Offer.Sold?):
            if (H := Hud?):
                H.HideOffer()
            return
        if (Current := CurrentOffer?, Current = Offer):
            set CurrentOffer = false
            BuyButton.SetInteractionText(BtMsg("Waiting for a brainrot..."))
            BuyButton.Disable()
            if (H := Hud?):
                H.HideOffer()
        MoveBetween(Visual, BoothPos(), ConveyorPos(ConveyorEndY), TravelSeconds)
        Drop := ConveyorPos(ConveyorEndY) - vector3{X := 0.0, Y := 0.0, Z := 220.0}
        MoveBetween(Visual, ConveyorPos(ConveyorEndY), Drop, 0.45)
        Visual.RemoveFromParent()

    # Moves an entity in a straight line with the keyframed movement component (smooth on clients).
    MoveBetween(Visual:entity, From:vector3, To:vector3, Seconds:float)<suspends>:void =
        Visual.SetGlobalTransform(FromTransform(transform{Translation := From, Rotation := PlotRot, Scale := vector3{X := 1.0, Y := 1.0, Z := 1.0}}))
        if (Mover := Visual.GetComponent[keyframed_movement_component]):
            Delta := keyframed_movement_delta:
                # Keyframe deltas are in the entity's local frame: undo the plot rotation.
                Transform := FromTransform(transform{Translation := PlotRot.Invert().RotateVector(To - From), Rotation := IdentityRotation(), Scale := vector3{X := 0.0, Y := 0.0, Z := 0.0}})
                Duration := Seconds
                Easing := linear_easing_function{}
            Mover.SetKeyframes(array{Delta}, oneshot_keyframed_movement_playback_mode{})
            Mover.Play()
            Sleep(Seconds)
        else:
            Sleep(Seconds)
        Visual.SetGlobalTransform(FromTransform(transform{Translation := To, Rotation := PlotRot, Scale := vector3{X := 1.0, Y := 1.0, Z := 1.0}}))

    # Graybox brainrot: rarity-colored body with cartoon eyes facing the player side (-X).
    SpawnBrainrotVisual(Def:bt_brainrot_def, At:vector3):entity =
        Root := bt_brainrot_entity{}
        Root.AddComponents(array{keyframed_movement_component{Entity := Root}})
        if (Plot := PlotRoot?):
            Plot.AddEntities(array{Root})
        Root.SetGlobalTransform(FromTransform(transform{Translation := At, Rotation := PlotRot, Scale := vector3{X := 1.0, Y := 1.0, Z := 1.0}}))
        S := GetRarity(Def.Rarity).Size
        EyeY := S * 0.22
        EyeZ := S * 0.66
        EyeSize := S * 0.24
        AddPart(Root, vector3{}, vector3{X := S, Y := S, Z := S}, BtMatRarity + Def.Rarity)
        AddPart(Root, vector3{X := -S * 0.5 - 1.0, Y := -EyeY, Z := EyeZ - EyeSize * 0.5}, vector3{X := 3.0, Y := EyeSize, Z := EyeSize}, BtMatWhite)
        AddPart(Root, vector3{X := -S * 0.5 - 1.0, Y := EyeY, Z := EyeZ - EyeSize * 0.5}, vector3{X := 3.0, Y := EyeSize, Z := EyeSize}, BtMatWhite)
        AddPart(Root, vector3{X := -S * 0.5 - 3.0, Y := -EyeY, Z := EyeZ - EyeSize * 0.3}, vector3{X := 3.0, Y := EyeSize * 0.5, Z := EyeSize * 0.5}, BtMatDark)
        AddPart(Root, vector3{X := -S * 0.5 - 3.0, Y := EyeY, Z := EyeZ - EyeSize * 0.3}, vector3{X := 3.0, Y := EyeSize * 0.5, Z := EyeSize * 0.5}, BtMatDark)
        Root

    # Child box of a brainrot (local position, no collision so it never shoves players).
    AddPart(Parent:entity, LocalPos:vector3, Size:vector3, Mat:int):void =
        Part := bt_part_entity{}
        Mesh := BT.Graybox.SM_GB_Box{Entity := Part}
        Part.AddComponents(array{Mesh})
        Parent.AddEntities(array{Part})
        Part.SetLocalTransform(FromTransform(MakeXform(LocalPos, IdentityRotation(), Size)))
        set Mesh.Collidable = false
        SetBoxMat(Mesh, Mat)

    # ---------- plot geometry ----------

    AddBox(Pos:vector3, Size:vector3, Mat:int):void =
        if (Plot := PlotRoot?):
            Part := bt_part_entity{}
            Mesh := BT.Graybox.SM_GB_Box{Entity := Part}
            Part.AddComponents(array{Mesh})
            Plot.AddEntities(array{Part})
            Part.SetGlobalTransform(FromTransform(MakeXform(ToWorld(Pos), PlotRot, Size)))
            SetBoxMat(Mesh, Mat)

    AddCylinder(Pos:vector3, Size:vector3, Mat:int):void =
        if (Plot := PlotRoot?):
            Part := bt_part_entity{}
            Mesh := BT.Graybox.SM_GB_Cylinder{Entity := Part}
            Part.AddComponents(array{Mesh})
            Plot.AddEntities(array{Part})
            Part.SetGlobalTransform(FromTransform(MakeXform(ToWorld(Pos), PlotRot, Size)))
            SetCylinderMat(Mesh, Mat)

    BuildPlot():void =
        if (Sim := GetSimulationEntity[]):
            for (Old : Sim.FindDescendantEntities(bt_plot_root), Old.Key = PlotIndex):
                Old.RemoveFromParent()
            Root := bt_plot_root{Key := PlotIndex}
            Sim.AddEntities(array{Root})
            Root.SetGlobalTransform(FromTransform(transform{Translation := Origin, Rotation := PlotRot, Scale := vector3{X := 1.0, Y := 1.0, Z := 1.0}}))
            set PlotRoot = option{Root}
        else:
            Print("BT: WARNING - no simulation entity, plot not built")
            return
        # Floor 30 x 24 m and a low wooden fence.
        AddBox(vector3{}, vector3{X := 3000.0, Y := 2400.0, Z := FloorTop}, BtMatGrass)
        AddBox(vector3{X := 1485.0, Y := 0.0, Z := FloorTop}, vector3{X := 30.0, Y := 2400.0, Z := 60.0}, BtMatWood)
        AddBox(vector3{X := -1485.0, Y := -750.0, Z := FloorTop}, vector3{X := 30.0, Y := 900.0, Z := 60.0}, BtMatWood)
        AddBox(vector3{X := -1485.0, Y := 750.0, Z := FloorTop}, vector3{X := 30.0, Y := 900.0, Z := 60.0}, BtMatWood)
        # Gate towards the hub and a bridge reaching the hub floor.
        AddBox(vector3{X := -1485.0, Y := -330.0, Z := FloorTop}, vector3{X := 60.0, Y := 60.0, Z := 420.0}, BtMatWood)
        AddBox(vector3{X := -1485.0, Y := 330.0, Z := FloorTop}, vector3{X := 60.0, Y := 60.0, Z := 420.0}, BtMatWood)
        AddBox(vector3{X := -1485.0, Y := 0.0, Z := FloorTop + 420.0}, vector3{X := 60.0, Y := 720.0, Z := 60.0}, BtMatWood)
        BridgeStart := -1500.0
        BridgeEnd := -(Distance(Origin, HubCenter) - HubRadius) - 40.0
        AddBox(vector3{X := (BridgeStart + BridgeEnd) * 0.5, Y := 0.0, Z := 0.0}, vector3{X := BridgeStart - BridgeEnd, Y := 600.0, Z := FloorTop}, BtMatWood)
        AddBox(vector3{X := 0.0, Y := 1185.0, Z := FloorTop}, vector3{X := 3000.0, Y := 30.0, Z := 60.0}, BtMatWood)
        AddBox(vector3{X := 0.0, Y := -1185.0, Z := FloorTop}, vector3{X := 3000.0, Y := 30.0, Z := 60.0}, BtMatWood)
        # Conveyor belt with white rails.
        AddBox(vector3{X := ConveyorX, Y := 50.0, Z := FloorTop}, vector3{X := 240.0, Y := 2500.0, Z := BeltTop - FloorTop}, BtMatDark)
        AddBox(vector3{X := ConveyorX - 135.0, Y := 50.0, Z := FloorTop}, vector3{X := 30.0, Y := 2500.0, Z := 50.0}, BtMatWhite)
        AddBox(vector3{X := ConveyorX + 135.0, Y := 50.0, Z := FloorTop}, vector3{X := 30.0, Y := 2500.0, Z := 50.0}, BtMatWhite)
        # Gold frame marking the booth spot.
        AddBox(vector3{X := ConveyorX, Y := BoothY - 160.0, Z := BeltTop}, vector3{X := 270.0, Y := 16.0, Z := 8.0}, BtMatGold)
        AddBox(vector3{X := ConveyorX, Y := BoothY + 160.0, Z := BeltTop}, vector3{X := 270.0, Y := 16.0, Z := 8.0}, BtMatGold)
        AddBox(vector3{X := ConveyorX - 240.0, Y := BoothY, Z := FloorTop}, vector3{X := 60.0, Y := 360.0, Z := 35.0}, BtMatWood)
        # Portal at the conveyor start.
        PortalY := ConveyorStartY - 20.0
        AddBox(vector3{X := ConveyorX - 175.0, Y := PortalY, Z := FloorTop}, vector3{X := 50.0, Y := 50.0, Z := 330.0}, BtMatDark)
        AddBox(vector3{X := ConveyorX + 175.0, Y := PortalY, Z := FloorTop}, vector3{X := 50.0, Y := 50.0, Z := 330.0}, BtMatDark)
        AddBox(vector3{X := ConveyorX, Y := PortalY, Z := FloorTop + 330.0}, vector3{X := 400.0, Y := 50.0, Z := 50.0}, BtMatDark)
        AddBox(vector3{X := ConveyorX, Y := PortalY - 15.0, Z := BeltTop}, vector3{X := 300.0, Y := 10.0, Z := 300.0}, BtMatPortal)
        # Drop pit at the conveyor end.
        AddBox(vector3{X := ConveyorX, Y := ConveyorEndY + 60.0, Z := 1.0}, vector3{X := 260.0, Y := 160.0, Z := FloorTop + 1.0}, BtMatDark)
        # 10 pedestals.
        for (X : PedestalRowsX, Y : PedestalColsY):
            AddCylinder(vector3{X := X, Y := Y, Z := FloorTop}, vector3{X := 170.0, Y := 170.0, Z := PedestalTop - FloorTop}, BtMatWhite)
        # Piggy bank pad.
        AddCylinder(vector3{X := -1150.0, Y := 0.0, Z := FloorTop}, vector3{X := 240.0, Y := 240.0, Z := 8.0}, BtMatGold)

    # ---------- shared hub (built by the plot with BuildHub = true) ----------

    AddHubPart(Root:entity, Pos:vector3, Size:vector3, Mat:int, IsRound:logic):void =
        Part := bt_part_entity{}
        if (IsRound?):
            Mesh := BT.Graybox.SM_GB_Cylinder{Entity := Part}
            Part.AddComponents(array{Mesh})
            SetCylinderMat(Mesh, Mat)
        else:
            Mesh := BT.Graybox.SM_GB_Box{Entity := Part}
            Part.AddComponents(array{Mesh})
            SetBoxMat(Mesh, Mat)
        Root.AddEntities(array{Part})
        Part.SetGlobalTransform(FromTransform(MakeXform(HubCenter + Pos, IdentityRotation(), Size)))

    BuildHubArea():void =
        if (Sim := GetSimulationEntity[]):
            for (Old : Sim.FindDescendantEntities(bt_plot_root), Old.Key = -1):
                Old.RemoveFromParent()
            Root := bt_plot_root{Key := -1}
            Sim.AddEntities(array{Root})
            Root.SetGlobalTransform(FromTransform(transform{Translation := HubCenter, Rotation := IdentityRotation(), Scale := vector3{X := 1.0, Y := 1.0, Z := 1.0}}))
            D := HubRadius * 2.0
            # Round plaza with a stone ring, a centre fountain (future Patryk statue) and four lamp posts.
            AddHubPart(Root, vector3{}, vector3{X := D, Y := D, Z := FloorTop}, BtMatWhite, true)
            AddHubPart(Root, vector3{}, vector3{X := D * 0.55, Y := D * 0.55, Z := FloorTop + 4.0}, BtMatGrass, true)
            AddHubPart(Root, vector3{}, vector3{X := 700.0, Y := 700.0, Z := FloorTop + 60.0}, BtMatWood, true)
            AddHubPart(Root, vector3{}, vector3{X := 560.0, Y := 560.0, Z := FloorTop + 66.0}, BtMatPortal, true)
            AddHubPart(Root, vector3{}, vector3{X := 160.0, Y := 160.0, Z := 420.0}, BtMatWhite, true)
            AddHubPart(Root, vector3{X := 0.0, Y := 0.0, Z := 420.0}, vector3{X := 260.0, Y := 260.0, Z := 260.0}, BtMatGold, false)
            for (Lamp : array{vector3{X := 1200.0, Y := 0.0, Z := 0.0}, vector3{X := -1200.0, Y := 0.0, Z := 0.0}, vector3{X := 0.0, Y := 1200.0, Z := 0.0}, vector3{X := 0.0, Y := -1200.0, Z := 0.0}}):
                AddHubPart(Root, Lamp, vector3{X := 40.0, Y := 40.0, Z := 380.0}, BtMatDark, true)
                AddHubPart(Root, Lamp + vector3{X := 0.0, Y := 0.0, Z := 380.0}, vector3{X := 90.0, Y := 90.0, Z := 60.0}, BtMatGold, false)
            Print("BT: hub built")
