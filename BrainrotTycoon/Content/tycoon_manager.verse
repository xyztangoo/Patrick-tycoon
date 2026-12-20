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
    UpgradeText : text_block
    StatusText : text_block
    var FlashVersion : int = 0

    ShowOffer(Def:bt_brainrot_def, Mutation:int):void =
        Rarity := GetRarity(Def.Rarity)
        OfferTitle.SetText(BtMsg(if (Mutation > 0) then "MUTATED!  {MutationName(Mutation)}x{FormatNum(MutationMult(Mutation))}  -  PRESS [E] AT THE BOOTH" else "ON THE CONVEYOR  -  PRESS [E] AT THE BOOTH"))
        OfferTitle.SetTextColor(if (Mutation > 0) then MutationColor(Mutation) else BtWhite)
        OfferName.SetText(BtMsg(DisplayName(Def, 0, Mutation)))
        OfferName.SetTextColor(Rarity.Tint)
        OfferInfo.SetText(BtMsg(Rarity.Name + "   |   ${FormatNum(OfferPrice(Def, Mutation))}   |   +${FormatNum(OwnedIncome(Def, 0, Mutation))}/s"))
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
        UpgradeText := MakeText(22.0, BtUpgradeBlue)
        StatusText := MakeText(20.0, BtWhite)
    Hud.Root.AddWidget(PointSlot(Hud.CashText, 0.5, 0.0, 0.0, 70.0))
    Hud.Root.AddWidget(PointSlot(Hud.IncomeText, 0.5, 0.0, 0.0, 122.0))
    Hud.Root.AddWidget(PointSlot(Hud.BankText, 0.5, 0.0, 0.0, 162.0))
    Hud.Root.AddWidget(PointSlot(Hud.OfferTitle, 0.5, 1.0, 0.0, -250.0))
    Hud.Root.AddWidget(PointSlot(Hud.OfferName, 0.5, 1.0, 0.0, -205.0))
    Hud.Root.AddWidget(PointSlot(Hud.OfferInfo, 0.5, 1.0, 0.0, -158.0))
    Hud.Root.AddWidget(PointSlot(Hud.FlashText, 0.5, 0.35, 0.0, 0.0))
    Hud.Root.AddWidget(PointSlot(Hud.UpgradeText, 0.5, 0.0, 0.0, 196.0))
    Hud.Root.AddWidget(PointSlot(Hud.StatusText, 0.5, 0.0, 0.0, 226.0))
    Hud.HideOffer()
    Hud.FlashText.SetVisibility(widget_visibility.Collapsed)
    Hud

# ---------- Scene Graph entity types ----------
bt_part_entity<public> := class<concrete>(entity){}
BtUpgradeBlue:color = color{R := 0.35, G := 0.75, B := 1.0}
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
BtMatDiamond:int = 6
BtMatSand:int = 20
BtMatSnow:int = 21

# ---------- worlds ----------
# Worlds unlock at the rebirth counts in BtWorldRebirths (generated); their brainrots join the portal pool.
WorldForRebirths(Count:int)<transacts>:int =
    var W : int = 1
    for (Index -> Need : BtWorldRebirths, Count >= Need, Index + 1 <= MaxWorld()):
        set W = Max(W, Index + 1)
    W
WorldName(World:int)<computes>:string = if (World = 2) then "TROPICAL BEACH" else if (World = 3) then "FROZEN PEAKS" else "MEADOW"
WorldFloorMat(World:int)<computes>:int = if (World = 2) then BtMatSand else if (World = 3) then BtMatSnow else BtMatGrass
MaxWorld()<transacts>:int =
    var M : int = 1
    for (Def : BtBrainrots, Def.World > M):
        set M = Def.World
    M
BtMatMutation:int = 6  # + mutation id (7 Frozen, 8 Rainbow, 9 Fire)

# ---------- tiers + mutations ----------
TierMult(Tier:int)<computes>:float = if (M := BtTierMults[Tier]) then M else 1.0
TierName(Tier:int)<computes>:string = if (Tier = 1) then "GOLD " else if (Tier = 2) then "DIAMOND " else ""
MutationMult(Id:int)<computes>:float =
    for (M : BtMutations, M.Id = Id):
        return M.Mult
    1.0
MutationName(Id:int)<computes>:string =
    for (M : BtMutations, M.Id = Id):
        return M.Name + " "
    ""
MutationColor(Id:int)<computes>:color =
    if (Id = 1) then color{R := 0.45, G := 0.85, B := 1.0}
    else if (Id = 2) then color{R := 1.0, G := 0.35, B := 0.9}
    else if (Id = 3) then color{R := 1.0, G := 0.45, B := 0.1}
    else BtWhite
OfferPrice(Def:bt_brainrot_def, Mutation:int)<computes>:float = Def.Price * MutationMult(Mutation)
OwnedIncome(Def:bt_brainrot_def, Tier:int, Mutation:int)<computes>:float = Def.Income * TierMult(Tier) * MutationMult(Mutation)
DisplayName(Def:bt_brainrot_def, Tier:int, Mutation:int)<computes>:string = TierName(Tier) + MutationName(Mutation) + Def.Name

SetBoxMat(Mesh:BT.Graybox.SM_GB_Box, Id:int):void =
    case (Id):
        0 => set Mesh.M_Body = BT.Graybox.MI_GB_Grass{}
        1 => set Mesh.M_Body = BT.Graybox.MI_GB_Dark{}
        2 => set Mesh.M_Body = BT.Graybox.MI_GB_White{}
        3 => set Mesh.M_Body = BT.Graybox.MI_GB_Portal{}
        4 => set Mesh.M_Body = BT.Graybox.MI_GB_Gold{}
        5 => set Mesh.M_Body = BT.Graybox.MI_GB_Wood{}
        6 => set Mesh.M_Body = BT.Graybox.MI_GB_Diamond{}
        7 => set Mesh.M_Body = BT.Graybox.MI_GB_Frozen{}
        8 => set Mesh.M_Body = BT.Graybox.MI_GB_Rainbow{}
        9 => set Mesh.M_Body = BT.Graybox.MI_GB_Fire{}
        20 => set Mesh.M_Body = BT.Graybox.MI_GB_Sand{}
        21 => set Mesh.M_Body = BT.Graybox.MI_GB_Snow{}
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
        6 => set Mesh.M_Body = BT.Graybox.MI_GB_Diamond{}
        7 => set Mesh.M_Body = BT.Graybox.MI_GB_Frozen{}
        8 => set Mesh.M_Body = BT.Graybox.MI_GB_Rainbow{}
        9 => set Mesh.M_Body = BT.Graybox.MI_GB_Fire{}
        _ => set Mesh.M_Body = BT.Graybox.MI_GB_White{}

# Glow ring under a brainrot: colour by rarity (0..5), or by mutation (1 Frozen, 2 Rainbow, 3 Fire) for the outer ring.
SetRarityRingMat(Mesh:BT.World.SM_BT_RarityRing, Rarity:int):void =
    case (Rarity):
        1 => set Mesh.M_GlowA = BT.World.MI_BT_Glow_Rare{}
        2 => set Mesh.M_GlowA = BT.World.MI_BT_Glow_Epic{}
        3 => set Mesh.M_GlowA = BT.World.MI_BT_Glow_Legendary{}
        4 => set Mesh.M_GlowA = BT.World.MI_BT_Glow_Mythic{}
        5 => set Mesh.M_GlowA = BT.World.MI_BT_Glow_Secret{}
        _ => set Mesh.M_GlowA = BT.World.MI_BT_Glow_Common{}

SetMutationRingMat(Mesh:BT.World.SM_BT_RarityRing, Mutation:int):void =
    case (Mutation):
        1 => set Mesh.M_GlowA = BT.World.MI_BT_Glow_Ice{}
        2 => set Mesh.M_GlowA = BT.World.MI_BT_Glow_Secret{}
        _ => set Mesh.M_GlowA = BT.World.MI_BT_Glow_Fire{}

MakeXform(Pos:vector3, Rot:rotation, Size:vector3):transform =
    transform{Translation := Pos, Rotation := Rot, Scale := Size * 0.01}

# ---------- runtime state ----------
bt_offer := class<unique>:
    Def : bt_brainrot_def
    Visual : entity
    Mutation : int = 0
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
    # Buys the next base upgrade (one button, it always offers the next one in the chain).
    @editable UpgradeButton : button_device = button_device{}
    # Shared hub kiosk that opens the Brainrotdex page (every plot listens; only the presser's own plot answers).
    @editable DexButton : button_device = button_device{}
    # Shared hub altar that opens the rebirth confirmation (same routing as the Dex kiosk).
    @editable RebirthButton : button_device = button_device{}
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
    # Testing aid: a brand-new save starts with this many base upgrades already bought (keep 0 for real play).
    @editable DevStartUpgrades : int = 0
    # Testing aid: a brand-new save gets 3 identical brainrots (one Rainbow) and merges them (keep false).
    @editable DevTestMerge : logic = false
    # Testing aid: every portal brainrot gets this mutation id (0 = normal random roll; keep 0).
    @editable DevForceMutation : int = 0
    # Testing aid: a brand-new save starts with this many rebirths (keep 0).
    @editable DevStartRebirths : int = 0
    # Testing aid: 3 s after joining, grant the rebirth requirement and rebirth once (keep false).
    @editable DevTestRebirth : logic = false
    # Testing aid: a brand-new save shows brainrots 1..36 on the pedestals (model review lineup; keep false).
    @editable DevShowcase : logic = false

    # Layout (cm, relative to this device; the plot floor top is at +20).
    FloorTop : float = 20.0
    ConveyorX : float = 1000.0
    ConveyorStartY : float = -1150.0
    BoothY : float = 0.0
    ConveyorEndY : float = 1250.0
    BeltTop : float = 50.0
    PedestalTop : float = 80.0
    # Character model height (cm) = base + (rarity Size - 70) x per-size, so rare ones grow but stay on their pedestal; yaw turns the model's front to the plot's local -X.
    BtModelBaseHeight : float = 115.0
    BtModelHeightPerSize : float = 1.2
    BtModelYaw : float = 90.0
    PlotHalfWidth : float = 1700.0
    BaseSlots : int = 10
    # Upgrade pad (in front of the gate, on the left when you walk in).
    UpgradePadX : float = -1100.0
    UpgradePadY : float = 1150.0
    # 36 pedestal spots in unlock order: the 10 starter ones in the middle, then outward, then the front and back rows.
    SlotLayout : []vector3 = array:
        vector3{X := 50.0, Y := -660.0, Z := 0.0}
        vector3{X := 50.0, Y := -330.0, Z := 0.0}
        vector3{X := 50.0, Y := 0.0, Z := 0.0}
        vector3{X := 50.0, Y := 330.0, Z := 0.0}
        vector3{X := 50.0, Y := 660.0, Z := 0.0}
        vector3{X := -300.0, Y := -660.0, Z := 0.0}
        vector3{X := -300.0, Y := -330.0, Z := 0.0}
        vector3{X := -300.0, Y := 0.0, Z := 0.0}
        vector3{X := -300.0, Y := 330.0, Z := 0.0}
        vector3{X := -300.0, Y := 660.0, Z := 0.0}
        vector3{X := 50.0, Y := -990.0, Z := 0.0}
        vector3{X := 50.0, Y := 990.0, Z := 0.0}
        vector3{X := -300.0, Y := -990.0, Z := 0.0}
        vector3{X := -300.0, Y := 990.0, Z := 0.0}
        vector3{X := 50.0, Y := -1320.0, Z := 0.0}
        vector3{X := 50.0, Y := 1320.0, Z := 0.0}
        vector3{X := -300.0, Y := -1320.0, Z := 0.0}
        vector3{X := -300.0, Y := 1320.0, Z := 0.0}
        vector3{X := 400.0, Y := 0.0, Z := 0.0}
        vector3{X := 400.0, Y := -330.0, Z := 0.0}
        vector3{X := 400.0, Y := 330.0, Z := 0.0}
        vector3{X := 400.0, Y := -660.0, Z := 0.0}
        vector3{X := 400.0, Y := 660.0, Z := 0.0}
        vector3{X := 400.0, Y := -990.0, Z := 0.0}
        vector3{X := 400.0, Y := 990.0, Z := 0.0}
        vector3{X := 400.0, Y := -1320.0, Z := 0.0}
        vector3{X := 400.0, Y := 1320.0, Z := 0.0}
        vector3{X := -650.0, Y := 0.0, Z := 0.0}
        vector3{X := -650.0, Y := -330.0, Z := 0.0}
        vector3{X := -650.0, Y := 330.0, Z := 0.0}
        vector3{X := -650.0, Y := 660.0, Z := 0.0}
        vector3{X := -650.0, Y := -660.0, Z := 0.0}
        vector3{X := -650.0, Y := 990.0, Z := 0.0}
        vector3{X := -650.0, Y := -990.0, Z := 0.0}
        vector3{X := -650.0, Y := 1320.0, Z := 0.0}
        vector3{X := -650.0, Y := -1320.0, Z := 0.0}
        # 36..47: Second Floor deck (Z = height above the ground floor).
        vector3{X := -650.0, Y := -165.0, Z := 380.0}
        vector3{X := -650.0, Y := 165.0, Z := 380.0}
        vector3{X := -300.0, Y := -165.0, Z := 380.0}
        vector3{X := -300.0, Y := 165.0, Z := 380.0}
        vector3{X := -650.0, Y := -495.0, Z := 380.0}
        vector3{X := -650.0, Y := 495.0, Z := 380.0}
        vector3{X := -300.0, Y := -495.0, Z := 380.0}
        vector3{X := -300.0, Y := 495.0, Z := 380.0}
        vector3{X := -650.0, Y := -825.0, Z := 380.0}
        vector3{X := -650.0, Y := 825.0, Z := 380.0}
        vector3{X := -300.0, Y := -825.0, Z := 380.0}
        vector3{X := -300.0, Y := 825.0, Z := 380.0}
        # 48..50: VIP Island (Mythic / Secret only, x2 income).
        vector3{X := 1050.0, Y := 2300.0, Z := 0.0}
        vector3{X := 1050.0, Y := 2050.0, Z := 0.0}
        vector3{X := 1050.0, Y := 2550.0, Z := 0.0}
    # Island expansions (upgrade Kind 5, Value = zone id) - stage 11A.
    ZoneGarden : int = 1
    ZoneDeck : int = 2
    ZoneVip : int = 3
    GroundSlotCount : int = 36
    VipFirstSlot : int = 48
    VipMinRarity : int = 4
    VipIncomeMult : float = 2.0
    GardenIncomeMult : float = 1.1
    # Annex bridges leave the side fences at plot-local X 560..760.
    ZoneGapX : float = 660.0
    ZoneGapHalf : float = 100.0
    AnnexX : float = 900.0
    AnnexY : float = 2300.0
    DeckTop : float = 400.0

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
    # Ids of the base upgrades the owner has bought (persisted in bt_save.Upgrades).
    var Bought : []int = array{}
    var PedestalGroup : ?entity = false
    var ZoneGroup : ?entity = false
    # Brainrot ids the owner ever bought (Brainrotdex, persisted in bt_save.DexBits, survives rebirth).
    var Dex : []int = array{}
    var DexPage : ?canvas = false
    # Brainrots still flying to their pedestal; merging waits until all have landed.
    var InFlight : int = 0
    var Rebirths : int = 0
    var BuiltWorld : int = 1
    var RebirthPage : ?canvas = false
    var RebirthPageReady : logic = false
    # Bumped whenever the plot is rebuilt; conveyor runs from an older plot stop.
    var PlotEpoch : int = 0

    OnBegin<override>()<suspends>:void =
        set Origin = GetTransform().Translation
        set PlotRot = GetTransform().Rotation
        GetBtRegistry().Release(PlotIndex)
        ResetSlots()
        BuildPlot()
        RebuildPedestals()
        if (BuildHub?):
            BuildHubArea()
            DexButton.SetInteractionText(BtMsg("Open Brainrotdex"))
            RebirthButton.SetInteractionText(BtMsg("Rebirth"))
        UpdateSign()
        BuyButton.InteractedWithEvent.Subscribe(OnBuyPressed)
        BuyButton.SetInteractionText(BtMsg("Waiting for a brainrot..."))
        BuyButton.Disable()
        UpgradeButton.InteractedWithEvent.Subscribe(OnUpgradePressed)
        DexButton.InteractedWithEvent.Subscribe(OnDexPressed)
        RebirthButton.InteractedWithEvent.Subscribe(OnRebirthPressed)
        RefreshUpgradeButton()
        CollectTrigger.SetMaxTriggerCount(0)
        CollectTrigger.SetResetDelay(0.0)
        CollectTrigger.TriggeredEvent.Subscribe(OnCollectTriggered)
        GetPlayspace().PlayerAddedEvent().Subscribe(OnPlayerAdded)
        GetPlayspace().PlayerRemovedEvent().Subscribe(OnPlayerRemoved)
        for (Player : GetPlayspace().GetPlayers()):
            OnPlayerAdded(Player)
        Print("BT: plot {PlotIndex} ready, {Slots.Length} pedestals")
        spawn{IncomeLoop()}
        spawn{FallRescueLoop()}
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
                BuyButton.SetInteractionText(BtMsg("Buy {DisplayName(Offer.Def, 0, Offer.Mutation)} - ${FormatNum(OfferPrice(Offer.Def, Offer.Mutation))}"))
                BuyButton.Enable()
                if (H := Hud?):
                    H.ShowOffer(Offer.Def, Offer.Mutation)
            Print("BT: plot {PlotIndex} owner assigned")

    OnPlayerRemoved(Player:player):void =
        if (Owner := MaybeOwner?, Owner = Player):
            # PlayerRemovedEvent: IsActive may already fail, so save without that check.
            SaveFor(Owner)
            GetBtRegistry().Release(PlotIndex)
            set MaybeOwner = false
            if (H := Hud?):
                H.HideOffer()
            set Hud = false
            # The waiting offer was rolled for the old owner; the next owner starts clean.
            set CurrentOffer = false
            set Cash = 0.0
            set Bank = 0.0
            set RunEarned = 0.0
            UpdateSign()
            BuyButton.SetInteractionText(BtMsg("Waiting for a brainrot..."))
            BuyButton.Disable()
            for (Index -> Slot : Slots, Owned := Slot?):
                Owned.Visual.RemoveFromParent()
            ResetSlots()
            set Bought = array{}
            set Dex = array{}
            set DexPage = false
            set InFlight = 0
            set Rebirths = 0
            set RebirthPage = false
            EnsurePlotWorld()
            RebuildPedestals()
            RefreshUpgradeButton()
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

    # The islands float over the void: anyone who falls FallRescueDepth below the islands is put back on their own plot
    # (by that plot's device) or, without a plot, on the hub (by the hub device).
    FallRescueDepth : float = 600.0

    FallRescueLoop()<suspends>:void =
        loop:
            Sleep(0.5)
            Limit := Min(Origin.Z, HubCenter.Z) - FallRescueDepth
            for (Player : GetPlayspace().GetPlayers(), Character := Player.GetFortCharacter[], Character.GetTransform().Translation.Z < Limit):
                if (Owner := GetBtRegistry().Owners[PlotIndex], Owner = Player):
                    if (Character.TeleportTo[ToWorld(vector3{X := -900.0, Y := -650.0, Z := FloorTop + 120.0}), PlotRot]) {}
                else if (BuildHub?, not GetBtRegistry().HasPlot(Player)?):
                    if (Character.TeleportTo[HubCenter + vector3{X := -900.0, Y := -400.0, Z := FloorTop + 120.0}, IdentityRotation()]) {}

    ResetSlots():void =
        EmptySlot : ?bt_owned = false
        var NewSlots : []?bt_owned = array{}
        for (Spot : SlotLayout):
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
            CurDex := Dex
            CurRebirths := Rebirths
            # Keep upgrade ids this version does not know (never lose a purchase).
            var CurBought : []int = Bought
            for (Id : Old.Upgrades, not FindUpgrade(Id)?):
                set CurBought += array{Id}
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
                Upgrades := CurBought
                Rebirths := CurRebirths
                DexBits := CurDex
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
        set Bought = array{}
        set Dex = array{}
        set Rebirths = 0
        if (ResetSaveOnJoin?):
            if (set BtSaves[Player] = bt_save{}) {}
            Print("BT: save wiped (ResetSaveOnJoin)")
        if (Save := BtSaves[Player], Save.LastSeen > 0.0):
            set Cash = Save.Cash
            set Bank = Save.Bank
            set RunEarned = Save.RunEarned
            set LifetimeEarned = Save.LifetimeEarned
            set Bought = for (Id : Save.Upgrades, FindUpgrade(Id)?):
                Id
            set Dex = Save.DexBits
            set Rebirths = Max(0, Save.Rebirths)
            EnsurePlotWorld()
            var Restored : int = 0
            for (Index -> Code : Save.Owned, Code > 0, Index < Slots.Length):
                if (Def := FindDef(DecodeId(Code))?):
                    Tier := DecodeTier(Code)
                    Mutation := DecodeMutation(Code)
                    Visual := SpawnBrainrotVisual(Def, SlotPosition(Index), Tier, Mutation)
                    Owned := bt_owned{Def := Def, Visual := Visual, Tier := Tier, Mutation := Mutation}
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
            for (Step := 1..DevStartUpgrades, Next := NextUpgrade()?):
                set Bought += array{Next.Id}
            if (DevStartRebirths > 0):
                set Rebirths = DevStartRebirths
                EnsurePlotWorld()
            if (DevTestRebirth?):
                spawn{DevRebirthLater()}
            if (DevTestMerge?, TestDef := BtBrainrots[0]):
                for (Index := 0..2):
                    TestMutation := if (Index = 1) then 2 else 0
                    TestVisual := SpawnBrainrotVisual(TestDef, SlotPosition(Index), 0, TestMutation)
                    if (set Slots[Index] = option{bt_owned{Def := TestDef, Visual := TestVisual, Mutation := TestMutation}}) {}
                AddToDex(TestDef)
                spawn{DevMergeLater()}
            if (DevShowcase?):
                for (Index -> Slot : Slots, Index < GroundSlotCount, ShowDef := BtBrainrots[Index]):
                    ShowVisual := SpawnBrainrotVisual(ShowDef, SlotPosition(Index), 0, 0)
                    if (set Slots[Index] = option{bt_owned{Def := ShowDef, Visual := ShowVisual}}) {}
            for (Index -> Slot : Slots, Index < DevStarterBrainrots):
                Def := RollBrainrot()
                Visual := SpawnBrainrotVisual(Def, SlotPosition(Index), 0, 0)
                if (set Slots[Index] = option{bt_owned{Def := Def, Visual := Visual}}) {}
                AddToDex(Def)
        RebuildPedestals()
        RefreshUpgradeButton()
        Print("BT: plot {PlotIndex} - {Bought.Length} upgrades, {UnlockedSlots()} pedestals unlocked, rebirths {Rebirths}, world {CurrentWorld()}, dex {DexCount()}, income {FormatNum(TotalIncome())}/s")
        SaveNow()

    IsOwner(Agent:agent)<transacts><decides>:void =
        Owner := MaybeOwner?
        Player := player[Agent]
        Owner = Player

    # ---------- economy ----------

    TotalIncome():float =
        var Sum : float = 0.0
        for (Index -> Slot : Slots, Owned := Slot?):
            SlotMult := if (Index >= VipFirstSlot) then VipIncomeMult else 1.0
            set Sum += OwnedIncome(Owned.Def, Owned.Tier, Owned.Mutation) * SlotMult
        GardenMult := if (HasZone[ZoneGarden]) then GardenIncomeMult else 1.0
        Sum * GardenMult * IncomeMultiplier * UpgradeProduct(3) * DexMultiplier() * RebirthMult()

    IncomeLoop()<suspends>:void =
        var Ticks : int = 0
        loop:
            Sleep(0.25)
            if (MaybeOwner?):
                set Bank += TotalIncome() * 0.25
            UpdateHud()
            set Ticks += 1
            if (Mod[Ticks, 8] = 0, HasAutoCollect[], Bank >= 1.0):
                CollectBank(true)
            if (Ticks >= 40):
                set Ticks = 0
                SaveNow()

    UpdateHud():void =
        if (H := Hud?):
            H.CashText.SetText(BtMsg("${FormatNum(Cash)}"))
            H.IncomeText.SetText(BtMsg("+${FormatNum(TotalIncome())}/s"))
            H.BankText.SetText(BtMsg("PIGGY BANK: ${FormatNum(Bank)}  -  step on the gold pad"))
            H.StatusText.SetText(BtMsg("WORLD {CurrentWorld()}: {WorldName(CurrentWorld())}   |   REBIRTH {Rebirths} (x{FormatNum(RebirthMult())})   |   next rebirth: ${FormatNum(RunEarned)} / ${FormatNum(RebirthCost())} earned"))

    FlashOwner(Text:string, InColor:color):void =
        if (H := Hud?):
            spawn{H.Flash(Text, InColor, 1.6)}

    OnCollectTriggered(MaybeAgent:?agent):void =
        if (Agent := MaybeAgent?, IsOwner[Agent], Bank >= 1.0):
            CollectBank(false)
            SaveNow()

    CollectBank(Quiet:logic):void =
        Amount := Bank
        set Cash += Amount
        set Bank = 0.0
        set RunEarned += Amount
        set LifetimeEarned += Amount
        if (not Quiet?):
            FlashOwner("+${FormatNum(Amount)}", BtGold)
        UpdateHud()
        RefreshRebirthPage()

    # Mythic/Secret go to a free VIP pedestal first; nothing else may stand there.
    FirstFreeSlot(Rarity:int)<transacts>:?int =
        if (Rarity >= VipMinRarity):
            for (Index -> Slot : Slots, Index >= VipFirstSlot, SlotOpen(Index)?, not Slot?):
                return option{Index}
        for (Index -> Slot : Slots, Index < VipFirstSlot, SlotOpen(Index)?, not Slot?):
            return option{Index}
        false

    SlotPosition(Index:int):vector3 =
        Spot := if (V := SlotLayout[Index]) then V else vector3{}
        ToWorld(vector3{X := Spot.X, Y := Spot.Y, Z := PedestalTop + Spot.Z})

    OnBuyPressed(Agent:agent):void =
        if (not IsOwner[Agent]):
            return
        if (Offer := CurrentOffer?, not Offer.Sold?):
            Price := OfferPrice(Offer.Def, Offer.Mutation)
            if (Cash < Price):
                FlashOwner("NOT ENOUGH CASH", BtRed)
                return
            if (SlotIndex := FirstFreeSlot(Offer.Def.Rarity)?):
                set Cash -= Price
                set Offer.Sold = true
                set CurrentOffer = false
                if (set Slots[SlotIndex] = option{bt_owned{Def := Offer.Def, Visual := Offer.Visual, Mutation := Offer.Mutation}}) {}
                BuyButton.SetInteractionText(BtMsg("Waiting for a brainrot..."))
                BuyButton.Disable()
                Offer.SoldEvent.Signal()
                FlashOwner("{DisplayName(Offer.Def, 0, Offer.Mutation)}!", GetRarity(Offer.Def.Rarity).Tint)
                AddToDex(Offer.Def)
                spawn{PlaceThenMerge(Offer.Visual, SlotPosition(SlotIndex))}
                UpdateHud()
                SaveNow()
            else if (Pair := FindMergePair(Offer.Def)?):
                # Pedestals full but this is the 3rd copy: buy it straight into a merge.
                set Cash -= Price
                set Offer.Sold = true
                set CurrentOffer = false
                BuyButton.SetInteractionText(BtMsg("Waiting for a brainrot..."))
                BuyButton.Disable()
                Offer.SoldEvent.Signal()
                Offer.Visual.RemoveFromParent()
                AddToDex(Offer.Def)
                MergeIntoPair(Offer.Def, Offer.Mutation, Pair(0), Pair(1))
                UpdateHud()
                SaveNow()
                spawn{MergeAll()}
            else:
                FlashOwner("ALL PEDESTALS ARE FULL", BtRed)

    # ---------- portal + conveyor ----------

    ConveyorPos(Y:float):vector3 = ToWorld(vector3{X := ConveyorX, Y := Y, Z := BeltTop})
    BoothPos():vector3 = ConveyorPos(BoothY)

    RollBrainrot():bt_brainrot_def =
        var Total : float = 0.0
        Luck := UpgradeProduct(2)
        World := CurrentWorld()
        for (Def : BtBrainrots, Def.World <= World):
            set Total += RollWeight(Def, Luck)
        Roll := GetRandomFloat(0.0, Total)
        var Acc : float = 0.0
        for (Def : BtBrainrots, Def.World <= World):
            set Acc += RollWeight(Def, Luck)
            if (Roll <= Acc):
                return Def
        BtDefaultDef

    PortalLoop()<suspends>:void =
        loop:
            if (MaybeOwner?):
                Def := RollBrainrot()
                spawn{RunConveyor(Def)}
                Sleep(EffectiveInterval())
            else:
                Sleep(1.0)

    RunConveyor(Def:bt_brainrot_def)<suspends>:void =
        Epoch := PlotEpoch
        Mutation := RollMutation()
        Visual := SpawnBrainrotVisual(Def, ConveyorPos(ConveyorStartY), 0, Mutation)
        MoveBetween(Visual, ConveyorPos(ConveyorStartY), BoothPos(), TravelSeconds)
        # The plot was rebuilt (new world) while travelling: this brainrot belongs to the old plot.
        if (Epoch <> PlotEpoch):
            Visual.RemoveFromParent()
            return
        Offer := bt_offer{Def := Def, Visual := Visual, Mutation := Mutation}
        set CurrentOffer = option{Offer}
        if (MaybeOwner?):
            BuyButton.SetInteractionText(BtMsg("Buy {DisplayName(Def, 0, Mutation)} - ${FormatNum(OfferPrice(Def, Mutation))}"))
            BuyButton.Enable()
        if (H := Hud?):
            H.ShowOffer(Def, Mutation)
        # Never wait longer than the portal interval, so two offers cannot share the booth.
        race:
            Sleep(Min(BoothSeconds, EffectiveInterval() - 0.5))
            Offer.SoldEvent.Await()
        if (Offer.Sold?):
            if (H := Hud?):
                H.HideOffer()
            return
        if (Epoch <> PlotEpoch):
            Visual.RemoveFromParent()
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
    SpawnBrainrotVisual(Def:bt_brainrot_def, At:vector3, Tier:int, Mutation:int):entity =
        Root := bt_brainrot_entity{}
        Root.AddComponents(array{keyframed_movement_component{Entity := Root}})
        if (Plot := PlotRoot?):
            Plot.AddEntities(array{Root})
        Root.SetGlobalTransform(FromTransform(transform{Translation := At, Rotation := PlotRot, Scale := vector3{X := 1.0, Y := 1.0, Z := 1.0}}))
        S := GetRarity(Def.Rarity).Size
        # Real character model (assets/characters, 100 cm tall, feet at 0) when one exists.
        Model := bt_part_entity{}
        HasModel := MakeCharacterMesh(Def.Id, Model, Tier)
        if (HasModel?):
            Root.AddEntities(array{Model})
            H := BtModelBaseHeight + (S - 70.0) * BtModelHeightPerSize
            Sway := IdleSway(Def.Rarity)
            Model.SetLocalTransform(FromTransform(MakeXform(vector3{}, MakeRotationFromYawPitchRollDegrees(BtModelYaw - Sway * 0.5, 0.0, 0.0), vector3{X := H, Y := H, Z := H})))
            StartIdle(Model, Def.Rarity, Sway, H / 100.0)
            AddRing(Root, 92.0, 1.0, Def.Rarity, 0)
            if (Mutation > 0):
                AddRing(Root, 108.0, 3.0, 0, Mutation)
            return Root
        EyeY := S * 0.22
        EyeZ := S * 0.66
        EyeSize := S * 0.24
        BodyMat := if (Tier = 1) then BtMatGold else if (Tier = 2) then BtMatDiamond else BtMatRarity + Def.Rarity
        AddPart(Root, vector3{}, vector3{X := S, Y := S, Z := S}, BodyMat)
        # Mutation: glowing base plate and a small glowing crest on top.
        if (Mutation > 0):
            AddPart(Root, vector3{X := 0.0, Y := 0.0, Z := 1.0}, vector3{X := S * 1.35, Y := S * 1.35, Z := 4.0}, BtMatMutation + Mutation)
            AddPart(Root, vector3{X := 0.0, Y := 0.0, Z := S}, vector3{X := S * 0.3, Y := S * 0.3, Z := S * 0.3}, BtMatMutation + Mutation)
        # Tier: a gold/diamond band around the body so merged ones read at a glance.
        if (Tier > 0):
            AddPart(Root, vector3{X := 0.0, Y := 0.0, Z := S * 0.12}, vector3{X := S * 1.08, Y := S * 1.08, Z := S * 0.12}, if (Tier = 2) then BtMatGold else BtMatWhite)
        AddPart(Root, vector3{X := -S * 0.5 - 1.0, Y := -EyeY, Z := EyeZ - EyeSize * 0.5}, vector3{X := 3.0, Y := EyeSize, Z := EyeSize}, BtMatWhite)
        AddPart(Root, vector3{X := -S * 0.5 - 1.0, Y := EyeY, Z := EyeZ - EyeSize * 0.5}, vector3{X := 3.0, Y := EyeSize, Z := EyeSize}, BtMatWhite)
        AddPart(Root, vector3{X := -S * 0.5 - 3.0, Y := -EyeY, Z := EyeZ - EyeSize * 0.3}, vector3{X := 3.0, Y := EyeSize * 0.5, Z := EyeSize * 0.5}, BtMatDark)
        AddPart(Root, vector3{X := -S * 0.5 - 3.0, Y := EyeY, Z := EyeZ - EyeSize * 0.3}, vector3{X := 3.0, Y := EyeSize * 0.5, Z := EyeSize * 0.5}, BtMatDark)
        Root

    # Idle "alive" motion of a character model: client-side ping-pong bob + sway, livelier for rarer brainrots.
    IdleSway(Rarity:int):float = if (Rarity >= 1) then 6.0 + Rarity * 3.0 else 0.0

    # Scale = the model's own uniform scale; keyframe deltas play in its scaled local space, so the bob is divided by it.
    StartIdle(Model:entity, Rarity:int, Sway:float, Scale:float):void =
        Mover := keyframed_movement_component{Entity := Model}
        Model.AddComponents(array{Mover})
        Bob := (4.0 + Rarity * 2.5) / Max(Scale, 0.1)
        Delta := keyframed_movement_delta:
            Transform := FromTransform(transform{Translation := vector3{X := 0.0, Y := 0.0, Z := Bob}, Rotation := MakeRotationFromYawPitchRollDegrees(Sway, 0.0, 0.0), Scale := vector3{X := 0.0, Y := 0.0, Z := 0.0}})
            Duration := GetRandomFloat(0.75, 1.05) * Max(0.6, 1.2 - Rarity * 0.1)
            Easing := ease_in_out_cubic_bezier_easing_function{}
        Mover.SetKeyframes(array{Delta}, pingpong_keyframed_movement_playback_mode{})
        Mover.Play()

    # Glowing ring at a brainrot's feet (Scale in %, 100 = 158 cm wide). Mutation > 0 colours it by mutation instead of rarity.
    AddRing(Root:entity, Scale:float, Z:float, Rarity:int, Mutation:int):void =
        Ring := bt_part_entity{}
        RingMesh := BT.World.SM_BT_RarityRing{Entity := Ring}
        set RingMesh.Collidable = false
        if (Mutation > 0) then SetMutationRingMat(RingMesh, Mutation) else SetRarityRingMat(RingMesh, Rarity)
        Ring.AddComponents(array{RingMesh})
        Root.AddEntities(array{Ring})
        Ring.SetLocalTransform(FromTransform(MakeXform(vector3{X := 0.0, Y := 0.0, Z := Z}, IdentityRotation(), vector3{X := Scale, Y := Scale, Z := 100.0})))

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
            set Mesh.Visible = false
            Part.AddComponents(array{Mesh})
            Plot.AddEntities(array{Part})
            Part.SetGlobalTransform(FromTransform(MakeXform(ToWorld(Pos), PlotRot, Size)))
            SetBoxMat(Mesh, Mat)

    AddCylinder(Pos:vector3, Size:vector3, Mat:int):void =
        if (Plot := PlotRoot?):
            Part := bt_part_entity{}
            Mesh := BT.Graybox.SM_GB_Cylinder{Entity := Part}
            set Mesh.Visible = false
            Part.AddComponents(array{Mesh})
            Plot.AddEntities(array{Part})
            Part.SetGlobalTransform(FromTransform(MakeXform(ToWorld(Pos), PlotRot, Size)))
            SetCylinderMat(Mesh, Mat)

    # Visual island for the current world (no collision; the hidden graybox boxes are the walkable shapes).
    AddPlotArt():void =
        if (Plot := PlotRoot?):
            Part := bt_part_entity{}
            World := CurrentWorld()
            Mesh:mesh_component = if (World = 2) then BT.World.SM_BT_Plot_W2{Entity := Part} else if (World >= 3) then BT.World.SM_BT_Plot_W3{Entity := Part} else BT.World.SM_BT_Plot_W1{Entity := Part}
            set Mesh.Collidable = false
            Part.AddComponents(array{Mesh})
            Plot.AddEntities(array{Part})
            Part.SetGlobalTransform(FromTransform(transform{Translation := Origin, Rotation := PlotRot, Scale := vector3{X := 1.0, Y := 1.0, Z := 1.0}}))

    BuildPlot():void =
        if (Sim := GetSimulationEntity[]):
            for (Old : Sim.FindDescendantEntities(bt_plot_root), Old.Key = PlotIndex):
                Old.RemoveFromParent()
            Root := bt_plot_root{Key := PlotIndex}
            Sim.AddEntities(array{Root})
            Root.SetGlobalTransform(FromTransform(transform{Translation := Origin, Rotation := PlotRot, Scale := vector3{X := 1.0, Y := 1.0, Z := 1.0}}))
            set PlotRoot = option{Root}
            set BuiltWorld = CurrentWorld()
        else:
            Print("BT: WARNING - no simulation entity, plot not built")
            return
        # Floor 30 x 24 m and a low wooden fence.
        AddBox(vector3{}, vector3{X := 3000.0, Y := PlotHalfWidth * 2.0, Z := FloorTop}, WorldFloorMat(CurrentWorld()))
        AddBox(vector3{X := 1485.0, Y := 0.0, Z := FloorTop}, vector3{X := 30.0, Y := PlotHalfWidth * 2.0, Z := 60.0}, BtMatWood)
        SideFence := PlotHalfWidth - 330.0
        AddBox(vector3{X := -1485.0, Y := -(330.0 + SideFence * 0.5), Z := FloorTop}, vector3{X := 30.0, Y := SideFence, Z := 60.0}, BtMatWood)
        AddBox(vector3{X := -1485.0, Y := 330.0 + SideFence * 0.5, Z := FloorTop}, vector3{X := 30.0, Y := SideFence, Z := 60.0}, BtMatWood)
        # Gate towards the hub and a bridge reaching the hub floor.
        AddBox(vector3{X := -1485.0, Y := -330.0, Z := FloorTop}, vector3{X := 60.0, Y := 60.0, Z := 420.0}, BtMatWood)
        AddBox(vector3{X := -1485.0, Y := 330.0, Z := FloorTop}, vector3{X := 60.0, Y := 60.0, Z := 420.0}, BtMatWood)
        AddBox(vector3{X := -1485.0, Y := 0.0, Z := FloorTop + 420.0}, vector3{X := 60.0, Y := 720.0, Z := 60.0}, BtMatWood)
        BridgeStart := -1500.0
        BridgeEnd := -(Distance(Origin, HubCenter) - HubRadius) - 40.0
        AddBox(vector3{X := (BridgeStart + BridgeEnd) * 0.5, Y := 0.0, Z := 0.0}, vector3{X := BridgeStart - BridgeEnd, Y := 600.0, Z := FloorTop}, BtMatWood)
        # Side fences leave a gap (X 560..760) for the annex bridges; RebuildZones closes it with a gate.
        for (Side : array{-1.0, 1.0}):
            AddBox(vector3{X := -476.0, Y := Side * (PlotHalfWidth - 15.0), Z := FloorTop}, vector3{X := 2048.0, Y := 30.0, Z := 60.0}, BtMatWood)
            AddBox(vector3{X := 1136.0, Y := Side * (PlotHalfWidth - 15.0), Z := FloorTop}, vector3{X := 728.0, Y := 30.0, Z := 60.0}, BtMatWood)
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
        # Upgrade pad (blue ring under the upgrade button).
        AddCylinder(vector3{X := UpgradePadX, Y := UpgradePadY, Z := FloorTop}, vector3{X := 260.0, Y := 260.0, Z := 6.0}, BtMatRarity + 1)
        # Piggy bank pad.
        AddCylinder(vector3{X := -1150.0, Y := 0.0, Z := FloorTop}, vector3{X := 240.0, Y := 240.0, Z := 8.0}, BtMatGold)
        AddPlotArt()

    # ---------- mutations, merge, Brainrotdex ----------

    DevRebirthLater()<suspends>:void =
        Sleep(3.0)
        set RunEarned = Max(RunEarned, RebirthCost())
        DoRebirth()

    DevMergeLater()<suspends>:void =
        Sleep(3.0)
        Merged := TryMergeOnce()
        Print("BT: dev merge test -> {if (Merged?) then "merged" else "nothing to merge"}")

    RollMutation():int =
        if (DevForceMutation > 0):
            return DevForceMutation
        Roll := GetRandomFloat(0.0, 1.0)
        var Acc : float = 0.0
        for (M : BtMutations):
            set Acc += M.Chance
            if (Roll < Acc):
                return M.Id
        0

    # Only ids that exist in this version count (unknown ids stay in the save but give nothing).
    DexCount()<transacts>:int =
        Known := for (Id : Dex, FindDef(Id)?):
            Id
        Known.Length

    DexMultiplier()<transacts>:float = 1.0 + BtDexBonusPerEntry * (DexCount() * 1.0)

    AddToDex(Def:bt_brainrot_def):void =
        if (not Dex.Find[Def.Id]):
            set Dex += array{Def.Id}
            FlashOwner("NEW IN BRAINROTDEX!  +1% income  ({DexCount()}/{BtBrainrots.Length})", BtGold)

    # Fly to the pedestal, then merge any 3-of-a-kind (cascades Gold -> Diamond).
    PlaceThenMerge(Visual:entity, To:vector3)<suspends>:void =
        set InFlight += 1
        MoveBetween(Visual, BoothPos(), To, 0.9)
        set InFlight -= 1
        if (InFlight > 0):
            return
        MergeAll()

    MergeAll()<suspends>:void =
        Sleep(0.15)
        loop:
            Merged := TryMergeOnce()
            if (not Merged?):
                break
            Sleep(0.6)

    # Finds 3 owned brainrots with the same id and tier (< Diamond) and fuses them into the first one's pedestal.
    TryMergeOnce():logic =
        for (Index -> Slot : Slots, Owned := Slot?, Owned.Tier < 2):
            Matches := for (Other -> OtherSlot : Slots, Other <> Index, Mate := OtherSlot?, Mate.Def.Id = Owned.Def.Id, Mate.Tier = Owned.Tier):
                Other
            if (First := Matches[0], Second := Matches[1]):
                var BestMutation : int = Owned.Mutation
                for (Pick : array{First, Second}, PickSlot := Slots[Pick], Mate := PickSlot?):
                    if (MutationMult(Mate.Mutation) > MutationMult(BestMutation)):
                        set BestMutation = Mate.Mutation
                    Mate.Visual.RemoveFromParent()
                    EmptySlot : ?bt_owned = false
                    if (set Slots[Pick] = EmptySlot) {}
                Owned.Visual.RemoveFromParent()
                NewTier := Owned.Tier + 1
                Visual := SpawnBrainrotVisual(Owned.Def, SlotPosition(Index), NewTier, BestMutation)
                if (set Slots[Index] = option{bt_owned{Def := Owned.Def, Visual := Visual, Tier := NewTier, Mutation := BestMutation}}) {}
                FlashOwner("MERGE!  {DisplayName(Owned.Def, NewTier, BestMutation)}  x{FormatNum(TierMult(NewTier))}", if (NewTier = 2) then MutationColor(1) else BtGold)
                UpdateHud()
                SaveNow()
                return true
        false

    # Two normal-tier copies of Def already on pedestals (for buying a 3rd when everything is full).
    FindMergePair(Def:bt_brainrot_def)<transacts>:?tuple(int, int) =
        Found := for (Index -> Slot : Slots, Owned := Slot?, Owned.Def.Id = Def.Id, Owned.Tier = 0):
            Index
        if (A := Found[0], B := Found[1]):
            option{(A, B)}
        else:
            false

    MergeIntoPair(Def:bt_brainrot_def, Mutation:int, Keep:int, Drop:int):void =
        var Best : int = Mutation
        for (Index : array{Keep, Drop}, Slot := Slots[Index], Owned := Slot?):
            if (MutationMult(Owned.Mutation) > MutationMult(Best)):
                set Best = Owned.Mutation
            Owned.Visual.RemoveFromParent()
        EmptySlot : ?bt_owned = false
        if (set Slots[Drop] = EmptySlot) {}
        Visual := SpawnBrainrotVisual(Def, SlotPosition(Keep), 1, Best)
        if (set Slots[Keep] = option{bt_owned{Def := Def, Visual := Visual, Tier := 1, Mutation := Best}}) {}
        FlashOwner("MERGE!  {DisplayName(Def, 1, Best)}  x{FormatNum(TierMult(1))}", BtGold)

    OnDexPressed(Agent:agent):void =
        if (IsOwner[Agent], Player := player[Agent], PlayerUI := GetPlayerUI[Player]):
            if (Old := DexPage?):
                PlayerUI.RemoveWidget(Old)
            Page := BuildDexPage(Player)
            PlayerUI.AddWidget(Page, player_ui_slot{InputMode := ui_input_mode.All})
            set DexPage = option{Page}

    CloseDex(Message:widget_message):void =
        if (Page := DexPage?, PlayerUI := GetPlayerUI[Message.Player]):
            PlayerUI.RemoveWidget(Page)
        set DexPage = false

    BuildDexPage(Player:player):canvas =
        Page := canvas{}
        Backdrop := canvas_slot:
            Widget := color_block{DefaultColor := BtBlack, DefaultOpacity := 0.82}
            Anchors := anchors{Minimum := vector2{X := 0.0, Y := 0.0}, Maximum := vector2{X := 1.0, Y := 1.0}}
            Offsets := margin{}
        Page.AddWidget(Backdrop)
        Title := MakeText(54.0, BtGold)
        Title.SetText(BtMsg("BRAINROTDEX   {DexCount()} / {BtBrainrots.Length}"))
        Page.AddWidget(PointSlot(Title, 0.5, 0.1, 0.0, 0.0))
        Bonus := MakeText(26.0, BtGreen)
        Bonus.SetText(BtMsg("+{DexCount()}% income from discoveries  -  buy every brainrot to complete the Dex"))
        Page.AddWidget(PointSlot(Bonus, 0.5, 0.1, 0.0, 52.0))
        for (Index -> Def : BtBrainrots):
            Col := Mod[Index, 4] or 0
            Row := Quotient[Index, 4] or 0
            Entry := MakeText(24.0, BtWhite)
            if (Dex.Find[Def.Id]):
                Entry.SetText(BtMsg(Def.Name))
                Entry.SetTextColor(GetRarity(Def.Rarity).Tint)
            else:
                Entry.SetText(BtMsg("? ? ?"))
                Entry.SetTextColor(color{R := 0.4, G := 0.4, B := 0.45})
            Page.AddWidget(PointSlot(Entry, 0.2 + 0.2 * (Col * 1.0), 0.24 + 0.095 * (Row * 1.0), 0.0, 0.0))
        Close := button_loud{DefaultText := BtMsg("CLOSE")}
        Close.OnClick().Subscribe(CloseDex)
        Page.AddWidget(PointSlot(Close, 0.5, 0.88, 0.0, 0.0))
        Page

    # ---------- rebirth + worlds ----------

    CurrentWorld()<transacts>:int = WorldForRebirths(Rebirths)
    RebirthCost()<transacts>:float = BtRebirthBaseCost * Pow(BtRebirthGrowth, Rebirths * 1.0)
    RebirthMult()<transacts>:float = Pow(BtRebirthMult, Rebirths * 1.0)

    # Rebuilds the plot when the owner's world differs from what is built (theme = floor material for now).
    EnsurePlotWorld():void =
        if (BuiltWorld <> CurrentWorld()):
            # The conveyor offer lives under the old plot root; drop it cleanly.
            set CurrentOffer = false
            BuyButton.SetInteractionText(BtMsg("Waiting for a brainrot..."))
            BuyButton.Disable()
            if (H := Hud?):
                H.HideOffer()
            set PlotEpoch += 1
            BuildPlot()
            set PedestalGroup = false
            RebuildPedestals()

    NextWorldHint()<transacts>:string =
        for (Index -> Need : BtWorldRebirths, Need > Rebirths, Index + 1 <= MaxWorld()):
            return "{WorldName(Index + 1)} unlocks at rebirth {Need}"
        "All worlds unlocked"

    OnRebirthPressed(Agent:agent):void =
        if (IsOwner[Agent], Player := player[Agent], PlayerUI := GetPlayerUI[Player]):
            if (Old := RebirthPage?):
                PlayerUI.RemoveWidget(Old)
            ShowRebirthPage(PlayerUI)

    ShowRebirthPage(PlayerUI:player_ui):void =
        Page := BuildRebirthPage()
        PlayerUI.AddWidget(Page, player_ui_slot{InputMode := ui_input_mode.All})
        set RebirthPage = option{Page}
        set RebirthPageReady = if (RunEarned >= RebirthCost()) then true else false

    # An open rebirth page re-checks the requirement after money is collected.
    RefreshRebirthPage():void =
        if (Old := RebirthPage?, not RebirthPageReady?, RunEarned >= RebirthCost(), Owner := MaybeOwner?, PlayerUI := GetPlayerUI[Owner]):
            PlayerUI.RemoveWidget(Old)
            ShowRebirthPage(PlayerUI)

    CloseRebirth(Message:widget_message):void =
        if (Page := RebirthPage?, PlayerUI := GetPlayerUI[Message.Player]):
            PlayerUI.RemoveWidget(Page)
        set RebirthPage = false

    ConfirmRebirth(Message:widget_message):void =
        CloseRebirth(Message)
        if (IsOwner[Message.Player]):
            DoRebirth()

    BuildRebirthPage():canvas =
        Page := canvas{}
        Backdrop := canvas_slot:
            Widget := color_block{DefaultColor := BtBlack, DefaultOpacity := 0.85}
            Anchors := anchors{Minimum := vector2{X := 0.0, Y := 0.0}, Maximum := vector2{X := 1.0, Y := 1.0}}
            Offsets := margin{}
        Page.AddWidget(Backdrop)
        Cost := RebirthCost()
        Ready := if (RunEarned >= Cost) then true else false
        NextMult := Pow(BtRebirthMult, (Rebirths + 1) * 1.0)
        NextWorld := WorldForRebirths(Rebirths + 1)
        Lines := array:
            ("REBIRTH {Rebirths + 1}", 60.0, BtGold)
            ("Earned this run: ${FormatNum(RunEarned)}  /  needed: ${FormatNum(Cost)}", 28.0, if (Ready?) then BtGreen else BtRed)
            ("YOU KEEP:  Brainrotdex  +  income x{FormatNum(NextMult)} forever", 26.0, BtGreen)
            ("YOU LOSE:  cash, brainrots on pedestals, base upgrades", 26.0, BtRed)
            (if (NextWorld > CurrentWorld()) then "NEW WORLD UNLOCKS: {WorldName(NextWorld)} - new brainrots in your portal!" else NextWorldHint(), 26.0, BtUpgradeBlue)
        for (Index -> Line : Lines):
            Label := MakeText(Line(1), Line(2))
            Label.SetText(BtMsg(Line(0)))
            Page.AddWidget(PointSlot(Label, 0.5, 0.2 + 0.09 * (Index * 1.0), 0.0, 0.0))
        Confirm := button_loud{DefaultText := BtMsg(if (Ready?) then "REBIRTH NOW" else "NOT ENOUGH YET")}
        Confirm.SetEnabled(Ready)
        Confirm.OnClick().Subscribe(ConfirmRebirth)
        Page.AddWidget(PointSlot(Confirm, 0.42, 0.75, 0.0, 0.0))
        Cancel := button_loud{DefaultText := BtMsg("CANCEL")}
        Cancel.OnClick().Subscribe(CloseRebirth)
        Page.AddWidget(PointSlot(Cancel, 0.58, 0.75, 0.0, 0.0))
        Page

    DoRebirth():void =
        if (RunEarned < RebirthCost()):
            FlashOwner("NOT ENOUGH EARNED FOR REBIRTH", BtRed)
            return
        OldWorld := CurrentWorld()
        set Rebirths += 1
        set Cash = StartCash
        set Bank = 0.0
        set RunEarned = 0.0
        set Bought = array{}
        for (Slot : Slots, Owned := Slot?):
            Owned.Visual.RemoveFromParent()
        ResetSlots()
        EnsurePlotWorld()
        RebuildPedestals()
        RefreshUpgradeButton()
        UpdateHud()
        # Save even if IsActive is flaky right now: a rebirth must never be lost.
        if (Owner := MaybeOwner?):
            SaveFor(Owner)
        Print("BT: plot {PlotIndex} rebirth -> {Rebirths}, world {CurrentWorld()}")
        if (CurrentWorld() > OldWorld):
            FlashOwner("NEW WORLD: {WorldName(CurrentWorld())}!", BtUpgradeBlue)
        else:
            FlashOwner("REBIRTH {Rebirths}!  income x{FormatNum(RebirthMult())}", BtGold)

    # ---------- base upgrades ----------

    UpgradeBought(Id:int)<transacts><decides>:void =
        Bought.Find[Id]

    # Product of Value over bought upgrades of one Kind (1 speed, 2 luck, 3 bank).
    UpgradeProduct(Kind:int)<transacts>:float =
        var P : float = 1.0
        for (Def : BtUpgrades, Def.Kind = Kind, UpgradeBought[Def.Id]):
            set P *= Def.Value
        P

    # Ground pedestals unlocked by the Extra Pedestals upgrades (max 36).
    GroundUnlocked()<transacts>:int =
        var Count : int = BaseSlots
        for (Def : BtUpgrades, Def.Kind = 0, UpgradeBought[Def.Id], Add := Int[Def.Value]):
            set Count += Add
        Min(Count, GroundSlotCount)

    HasZone(Zone:int)<transacts><decides>:void =
        Found := for (Def : BtUpgrades, Def.Kind = 5, UpgradeBought[Def.Id], Int[Def.Value] = Zone):
            Def.Id
        Found.Length > 0

    SlotOpen(Index:int)<transacts>:logic =
        if (Index < GroundSlotCount) then logic{Index < GroundUnlocked()}
        else if (Index < VipFirstSlot) then logic{HasZone[ZoneDeck]}
        else logic{HasZone[ZoneVip]}

    UnlockedSlots()<transacts>:int =
        var Count : int = 0
        for (Index -> Spot : SlotLayout, SlotOpen(Index)?):
            set Count += 1
        Count

    HasAutoCollect()<transacts><decides>:void =
        Found := for (Def : BtUpgrades, Def.Kind = 4, UpgradeBought[Def.Id]):
            Def.Id
        Found.Length > 0

    EffectiveInterval()<transacts>:float = Max(1.5, PortalInterval * UpgradeProduct(1))

    RollWeight(Def:bt_brainrot_def, Luck:float)<computes>:float =
        if (Def.Rarity >= 1) then Def.Weight * Luck else Def.Weight

    NextUpgrade()<transacts>:?bt_upgrade_def =
        for (Def : BtUpgrades, not UpgradeBought[Def.Id], (Def.Requires = 0 or UpgradeBought[Def.Requires])):
            return option{Def}
        false

    RefreshUpgradeButton():void =
        if (not MaybeOwner?):
            UpgradeButton.SetInteractionText(BtMsg("Upgrades"))
            UpgradeButton.Disable()
            if (H := Hud?):
                H.UpgradeText.SetText(BtMsg(""))
        else if (Next := NextUpgrade()?):
            UpgradeButton.SetInteractionText(BtMsg("Upgrade: {Next.Name} - ${FormatNum(Next.Cost)}"))
            UpgradeButton.Enable()
            if (H := Hud?):
                H.UpgradeText.SetText(BtMsg("NEXT UPGRADE: {Next.Name}  -  ${FormatNum(Next.Cost)}  (blue pad by the gate)"))
        else:
            UpgradeButton.SetInteractionText(BtMsg("All upgrades bought!"))
            UpgradeButton.Disable()
            if (H := Hud?):
                H.UpgradeText.SetText(BtMsg("ALL UPGRADES BOUGHT"))

    OnUpgradePressed(Agent:agent):void =
        if (not IsOwner[Agent]):
            return
        if (Next := NextUpgrade()?):
            if (Cash < Next.Cost):
                FlashOwner("NOT ENOUGH CASH", BtRed)
                return
            set Cash -= Next.Cost
            set Bought += array{Next.Id}
            if (Next.Kind = 0 or Next.Kind = 5):
                RebuildPedestals()
            FlashOwner("{Next.Name}!", BtUpgradeBlue)
            RefreshUpgradeButton()
            UpdateHud()
            SaveNow()

    # Unlocked spots get a white pedestal, locked ones a dark disc that hints at the expansion.
    RebuildPedestals():void =
        if (Old := PedestalGroup?):
            Old.RemoveFromParent()
        set PedestalGroup = false
        if (Plot := PlotRoot?):
            Group := bt_part_entity{}
            Plot.AddEntities(array{Group})
            Group.SetGlobalTransform(FromTransform(transform{Translation := Origin, Rotation := PlotRot, Scale := vector3{X := 1.0, Y := 1.0, Z := 1.0}}))
            set PedestalGroup = option{Group}
            for (Index -> Spot : SlotLayout):
                Open := SlotOpen(Index)
                # Deck / VIP spots only exist once their zone is bought.
                if (Open? or Index < GroundSlotCount):
                    At := ToWorld(vector3{X := Spot.X, Y := Spot.Y, Z := FloorTop + Spot.Z})
                    # Art pedestal (marble + gold, gold + black on VIP) or a locked "+" spot; no collision.
                    Art := bt_part_entity{}
                    ArtMesh:mesh_component = if (not Open?) then BT.World.SM_BT_PedestalLocked{Entity := Art} else if (Index >= VipFirstSlot) then BT.World.SM_BT_PedestalVIP{Entity := Art} else BT.World.SM_BT_Pedestal{Entity := Art}
                    set ArtMesh.Collidable = false
                    Art.AddComponents(array{ArtMesh})
                    Group.AddEntities(array{Art})
                    Art.SetGlobalTransform(FromTransform(transform{Translation := At, Rotation := PlotRot, Scale := vector3{X := 1.0, Y := 1.0, Z := 1.0}}))
                    # Hidden cylinder = the walkable pedestal shape.
                    if (Open?):
                        Part := bt_part_entity{}
                        Mesh := BT.Graybox.SM_GB_Cylinder{Entity := Part}
                        set Mesh.Visible = false
                        Part.AddComponents(array{Mesh})
                        Group.AddEntities(array{Part})
                        Part.SetGlobalTransform(FromTransform(MakeXform(At, PlotRot, vector3{X := 170.0, Y := 170.0, Z := PedestalTop - FloorTop})))
            RebuildZones()

    # ---------- island expansions (stage 11A) ----------

    # Hidden walkable box in plot-local cm (bottom-centre pivot), child of the zone group.
    AddZoneBox(Group:entity, Pos:vector3, Size:vector3):void =
        Part := bt_part_entity{}
        Mesh := BT.Graybox.SM_GB_Box{Entity := Part}
        set Mesh.Visible = false
        Part.AddComponents(array{Mesh})
        Group.AddEntities(array{Part})
        Part.SetGlobalTransform(FromTransform(MakeXform(ToWorld(Pos), PlotRot, Size)))

    # Art mesh placed with the plot transform (meshes are modelled in plot-local space).
    AddZoneArt(Group:entity, Art:entity, Mesh:mesh_component, Pos:vector3, Yaw:float):void =
        set Mesh.Collidable = false
        Art.AddComponents(array{Mesh})
        Group.AddEntities(array{Art})
        Rot := MakeRotationFromYawPitchRollDegrees(Yaw, 0.0, 0.0).RotateBy(PlotRot)
        Art.SetGlobalTransform(FromTransform(transform{Translation := ToWorld(Pos), Rotation := Rot, Scale := vector3{X := 1.0, Y := 1.0, Z := 1.0}}))

    # Annex island floor, bridge and fence (Side = -1 garden, +1 VIP).
    AddAnnexColliders(Group:entity, Side:float):void =
        AddZoneBox(Group, vector3{X := AnnexX, Y := Side * AnnexY, Z := 0.0}, vector3{X := 1000.0, Y := 900.0, Z := FloorTop})
        AddZoneBox(Group, vector3{X := ZoneGapX, Y := Side * 1770.0, Z := 0.0}, vector3{X := ZoneGapHalf * 2.0, Y := 190.0, Z := FloorTop})
        AddZoneBox(Group, vector3{X := AnnexX, Y := Side * 2737.0, Z := FloorTop}, vector3{X := 1000.0, Y := 16.0, Z := 90.0})
        AddZoneBox(Group, vector3{X := 415.0, Y := Side * AnnexY, Z := FloorTop}, vector3{X := 16.0, Y := 900.0, Z := 90.0})
        AddZoneBox(Group, vector3{X := 1385.0, Y := Side * AnnexY, Z := FloorTop}, vector3{X := 16.0, Y := 900.0, Z := 90.0})
        AddZoneBox(Group, vector3{X := 481.0, Y := Side * 1865.0, Z := FloorTop}, vector3{X := 133.0, Y := 16.0, Z := 90.0})
        AddZoneBox(Group, vector3{X := 1079.0, Y := Side * 1865.0, Z := FloorTop}, vector3{X := 613.0, Y := 16.0, Z := 90.0})
        for (RailX : array{ZoneGapX - ZoneGapHalf + 5.0, ZoneGapX + ZoneGapHalf - 5.0}):
            AddZoneBox(Group, vector3{X := RailX, Y := Side * 1770.0, Z := FloorTop}, vector3{X := 10.0, Y := 190.0, Z := 100.0})

    # Closed gate in a side-fence gap until its annex is bought (sign faces the plot).
    AddZoneGate(Group:entity, Side:float):void =
        Art := bt_part_entity{}
        AddZoneArt(Group, Art, BT.World.SM_BT_ZoneGate{Entity := Art}, vector3{X := ZoneGapX, Y := Side * (PlotHalfWidth - 15.0), Z := 0.0}, if (Side < 0.0) then 180.0 else 0.0)
        AddZoneBox(Group, vector3{X := ZoneGapX, Y := Side * (PlotHalfWidth - 15.0), Z := FloorTop}, vector3{X := ZoneGapHalf * 2.0, Y := 24.0, Z := 140.0})

    RebuildZones():void =
        if (Old := ZoneGroup?):
            Old.RemoveFromParent()
        set ZoneGroup = false
        if (Plot := PlotRoot?):
            Group := bt_part_entity{}
            Plot.AddEntities(array{Group})
            Group.SetGlobalTransform(FromTransform(transform{Translation := Origin, Rotation := PlotRot, Scale := vector3{X := 1.0, Y := 1.0, Z := 1.0}}))
            set ZoneGroup = option{Group}
            # Garden Island (-Y side): +10% income.
            if (HasZone[ZoneGarden]):
                Art := bt_part_entity{}
                AddZoneArt(Group, Art, BT.World.SM_BT_ZoneGarden{Entity := Art}, vector3{}, 0.0)
                AddAnnexColliders(Group, -1.0)
            else:
                AddZoneGate(Group, -1.0)
            # VIP Island (+Y side): 3 golden pedestals, x2 income for Mythic / Secret.
            if (HasZone[ZoneVip]):
                Art := bt_part_entity{}
                AddZoneArt(Group, Art, BT.World.SM_BT_ZoneVIP{Entity := Art}, vector3{}, 0.0)
                AddAnnexColliders(Group, 1.0)
                AddZoneBox(Group, vector3{X := 1300.0, Y := AnnexY, Z := FloorTop}, vector3{X := 40.0, Y := 600.0, Z := 220.0})
                for (ArchX : array{540.0, 780.0}):
                    AddZoneBox(Group, vector3{X := ArchX, Y := 1880.0, Z := FloorTop}, vector3{X := 36.0, Y := 36.0, Z := 340.0})
            else:
                AddZoneGate(Group, 1.0)
            # Second Floor: deck over the front pedestal rows, stairs on the -Y side.
            if (HasZone[ZoneDeck]):
                Art := bt_part_entity{}
                AddZoneArt(Group, Art, BT.World.SM_BT_Deck{Entity := Art}, vector3{}, 0.0)
                AddZoneBox(Group, vector3{X := -475.0, Y := -100.0, Z := DeckTop - 12.0}, vector3{X := 650.0, Y := 3100.0, Z := 12.0})
                StairRun := 37.5
                StairRise := (DeckTop - FloorTop) / 16.0
                for (Step := 0..15):
                    AddZoneBox(Group, vector3{X := -1400.0 + StairRun * (Step * 1.0 + 0.5), Y := -1560.0, Z := 0.0}, vector3{X := StairRun + 1.0, Y := 200.0, Z := FloorTop + StairRise * ((Step + 1) * 1.0)})
                # Railings: back (+X), both ends, and the -X side beside the stairs.
                AddZoneBox(Group, vector3{X := -158.0, Y := -100.0, Z := DeckTop}, vector3{X := 16.0, Y := 3084.0, Z := 110.0})
                AddZoneBox(Group, vector3{X := -475.0, Y := 1442.0, Z := DeckTop}, vector3{X := 650.0, Y := 16.0, Z := 110.0})
                AddZoneBox(Group, vector3{X := -475.0, Y := -1642.0, Z := DeckTop}, vector3{X := 650.0, Y := 16.0, Z := 110.0})
                AddZoneBox(Group, vector3{X := -792.0, Y := -4.0, Z := DeckTop}, vector3{X := 16.0, Y := 2892.0, Z := 110.0})
                for (PillarX : array{-788.0, -162.0}, PillarY : array{-1630.0, -1010.0, -390.0, 230.0, 850.0, 1430.0}):
                    AddZoneBox(Group, vector3{X := PillarX, Y := PillarY, Z := FloorTop}, vector3{X := 36.0, Y := 36.0, Z := DeckTop - 60.0 - FloorTop})

    # ---------- shared hub (built by the plot with BuildHub = true) ----------

    AddHubPart(Root:entity, Pos:vector3, Size:vector3, Mat:int, IsRound:logic):void =
        Part := bt_part_entity{}
        if (IsRound?):
            Mesh := BT.Graybox.SM_GB_Cylinder{Entity := Part}
            set Mesh.Visible = false
            Part.AddComponents(array{Mesh})
            SetCylinderMat(Mesh, Mat)
        else:
            Mesh := BT.Graybox.SM_GB_Box{Entity := Part}
            set Mesh.Visible = false
            Part.AddComponents(array{Mesh})
            SetBoxMat(Mesh, Mat)
        Root.AddEntities(array{Part})
        Part.SetGlobalTransform(FromTransform(MakeXform(HubCenter + Pos, IdentityRotation(), Size)))

    # Hub visuals: island + fountain + kiosk + altar (one mesh), the cloud sea and the Patryk statue. No collision.
    AddHubArt(Root:entity, Mesh:mesh_component, Part:entity, Pos:vector3, Yaw:float, Size:float):void =
        set Mesh.Collidable = false
        Part.AddComponents(array{Mesh})
        Root.AddEntities(array{Part})
        Part.SetGlobalTransform(FromTransform(MakeXform(HubCenter + Pos, MakeRotationFromYawPitchRollDegrees(Yaw, 0.0, 0.0), vector3{X := Size, Y := Size, Z := Size})))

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
            # Brainrotdex kiosk (between the bridges to plot 0 and plot 1).
            Kiosk := vector3{X := 1732.0, Y := 1000.0, Z := 0.0}
            AddHubPart(Root, Kiosk, vector3{X := 420.0, Y := 420.0, Z := FloorTop + 30.0}, BtMatGold, true)
            AddHubPart(Root, Kiosk + vector3{X := 0.0, Y := 0.0, Z := FloorTop + 30.0}, vector3{X := 300.0, Y := 300.0, Z := 420.0}, BtMatDark, true)
            AddHubPart(Root, Kiosk + vector3{X := 0.0, Y := 0.0, Z := FloorTop + 450.0}, vector3{X := 360.0, Y := 360.0, Z := 40.0}, BtMatPortal, true)
            # Rebirth altar (between the bridges to plot 2 and plot 3).
            Altar := vector3{X := -1732.0, Y := 1000.0, Z := 0.0}
            AddHubPart(Root, Altar, vector3{X := 420.0, Y := 420.0, Z := FloorTop + 30.0}, BtMatDark, true)
            AddHubPart(Root, Altar + vector3{X := 0.0, Y := 0.0, Z := FloorTop + 30.0}, vector3{X := 260.0, Y := 260.0, Z := 300.0}, BtMatWhite, true)
            AddHubPart(Root, Altar + vector3{X := 0.0, Y := 0.0, Z := FloorTop + 330.0}, vector3{X := 200.0, Y := 200.0, Z := 200.0}, BtMatRarity + 4, false)
            HubPart := bt_part_entity{}
            AddHubArt(Root, BT.World.SM_BT_Hub{Entity := HubPart}, HubPart, vector3{}, 0.0, 100.0)
            SkyPart := bt_part_entity{}
            AddHubArt(Root, BT.World.SM_BT_Clouds{Entity := SkyPart}, SkyPart, vector3{}, 0.0, 100.0)
            StatuePart := bt_part_entity{}
            AddHubArt(Root, BT.Characters.SM_BR_SEC01{Entity := StatuePart}, StatuePart, vector3{X := 0.0, Y := -2050.0, Z := 130.0}, 0.0, 340.0)
            # Hidden colliders for the art: statue plinth, planters, outer lamps, tree trunks.
            AddHubPart(Root, vector3{X := 0.0, Y := -2050.0, Z := 0.0}, vector3{X := 300.0, Y := 300.0, Z := 130.0}, BtMatWhite, true)
            for (K := 0..11):
                A := (15.0 + 30.0 * K) * PiFloat / 180.0
                AddHubPart(Root, vector3{X := Cos(A) * 2560.0, Y := Sin(A) * 2560.0, Z := 0.0}, vector3{X := 220.0, Y := 220.0, Z := 100.0}, BtMatWhite, true)
            for (K := 0..5):
                A := (30.0 + 60.0 * K) * PiFloat / 180.0
                AddHubPart(Root, vector3{X := Cos(A) * 2850.0, Y := Sin(A) * 2850.0, Z := 0.0}, vector3{X := 40.0, Y := 40.0, Z := 350.0}, BtMatDark, true)
            for (Deg : array{210.0, 330.0}):
                A := Deg * PiFloat / 180.0
                AddHubPart(Root, vector3{X := Cos(A) * 2150.0, Y := Sin(A) * 2150.0, Z := 0.0}, vector3{X := 60.0, Y := 60.0, Z := 400.0}, BtMatWood, true)
                AddHubPart(Root, vector3{X := Cos(A) * 2150.0 + Cos(A + 1.2) * 380.0, Y := Sin(A) * 2150.0 + Sin(A + 1.2) * 380.0, Z := 0.0}, vector3{X := 60.0, Y := 60.0, Z := 350.0}, BtMatWood, true)
            Print("BT: hub built")
