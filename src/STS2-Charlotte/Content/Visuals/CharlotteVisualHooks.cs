using System.Linq;
using System.Threading.Tasks;
using MegaCrit.Sts2.Core.Entities.Creatures;
using MegaCrit.Sts2.Core.Entities.Cards;
using MegaCrit.Sts2.Core.Entities.Players;
using MegaCrit.Sts2.Core.GameActions.Multiplayer;
using MegaCrit.Sts2.Core.Models;
using STS2RitsuLib.Interop.AutoRegistration;
using STS2RitsuLib.Models;
using CharlotteMod.Content.Characters;
using CharlotteMod.Content.Cards;
using CharlotteMod.Content.Visuals.CombatAnimation;

namespace CharlotteMod.Content.Visuals;

/// <summary>独立于遗物的预热与待机生命状态刷新；攻击／受击／死亡由游戏原生触发路由。</summary>
[RegisterSingleton]
public sealed class CharlotteVisualHooks : HookedSingletonModel
{
    public CharlotteVisualHooks() : base(HookType.Combat) { }

    public override Task BeforeCombatStart()
    {
        if (CurrentCombatState?.Players.Any(player => player.Character is Charlotte) == true)
            CharlotteCombatVisuals.Prewarm();
        return Task.CompletedTask;
    }

    public override Task AfterPlayerTurnStart(PlayerChoiceContext choiceContext, Player player)
    {
        if (player.Character is Charlotte) CharlotteCombatVisuals.Refresh(player.Creature);
        return Task.CompletedTask;
    }

    public override Task AfterCurrentHpChanged(Creature creature, decimal delta)
    {
        if (creature.Player?.Character is Charlotte) CharlotteCombatVisuals.Refresh(creature);
        return Task.CompletedTask;
    }

    public override Task BeforeCardPlayed(CardPlay cardPlay)
    {
        Player player = cardPlay.GetPlayer();
        if (player.Character is Charlotte && cardPlay.Card is CharlotteCardBase && cardPlay.Card.Type is CardType.Skill or CardType.Power)
            CharlotteCombatVisuals.PlayCardGesture(player.Creature, cardPlay.Card.Type == CardType.Power);
        return Task.CompletedTask;
    }
}
