# BRAINROT TYCOON - persistent player save.
# RULES AFTER PUBLISHING: never remove, rename or change the type of a field. Only ADD new fields, always with a
# default value, and bump BtCurrentSaveVersion when the meaning of the data changes (migrate in LoadSave).
# Limit: 256 KB per player, max 4 persistent weak_maps per island (we use 1).

using { /Verse.org/Simulation }

BtCurrentSaveVersion:int = 1

bt_save := class<final><persistable>:
    Version : int = 1
    Cash : float = 0.0
    Bank : float = 0.0
    # Cash collected in the current rebirth run (rebirth cost is measured in it) and over the whole account.
    RunEarned : float = 0.0
    LifetimeEarned : float = 0.0
    # One entry per pedestal: 0 = empty, else EncodeOwned(Id, Tier, Mutation).
    Owned : []int = array{}
    # Ids of bought base upgrades (stage 7).
    Upgrades : []int = array{}
    Rebirths : int = 0
    # Brainrotdex discovery bits (stage 8).
    DexBits : []int = array{}
    # GetSecondsSinceEpoch() of the last save (offline income).
    LastSeen : float = 0.0
    # Daily reward streak and its last claim time (stage 13).
    DailyStreak : int = 0
    LastDaily : float = 0.0
    QuestState : []int = array{}
    Settings : []int = array{}

var BtSaves : weak_map(player, bt_save) = map{}

# Tier: 0 normal, 1 gold, 2 diamond. Mutation: 0 none, 1 rainbow, 2 frozen, 3 fire.
EncodeOwned(Id:int, Tier:int, Mutation:int)<computes>:int = Id + Tier * 1000 + Mutation * 100000

DecodeId(Code:int)<computes>:int =
    if (M := Mod[Code, 1000]) then M else 0

DecodeTier(Code:int)<computes>:int =
    if (Q := Quotient[Code, 1000], M := Mod[Q, 100]) then M else 0

DecodeMutation(Code:int)<computes>:int =
    if (Q := Quotient[Code, 100000]) then Q else 0

FindDef(Id:int)<computes>:?bt_brainrot_def =
    for (Def : BtBrainrots, Def.Id = Id):
        return option{Def}
    false

# "2h 15m" / "45m" / "30s"
FormatDuration(Seconds:float):string =
    Total := if (T := Floor[Seconds]) then T else 0
    Hours := if (H := Quotient[Total, 3600]) then H else 0
    Minutes := if (M := Quotient[Total - Hours * 3600, 60]) then M else 0
    if (Hours > 0):
        ToString(Hours) + "h " + ToString(Minutes) + "m"
    else if (Minutes > 0):
        ToString(Minutes) + "m"
    else:
        ToString(Total) + "s"

FindUpgrade(Id:int)<computes>:?bt_upgrade_def =
    for (Def : BtUpgrades, Def.Id = Id):
        return option{Def}
    false
