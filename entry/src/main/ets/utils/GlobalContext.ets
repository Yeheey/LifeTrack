import { common } from '@kit.AbilityKit';

export class GlobalContext {
  private static abilityContext: common.UIAbilityContext | undefined = undefined;

  static setContext(context: common.UIAbilityContext): void {
    GlobalContext.abilityContext = context;
  }

  static hasContext(): boolean {
    return GlobalContext.abilityContext !== undefined;
  }

  static getContext(): common.UIAbilityContext {
    if (GlobalContext.abilityContext === undefined) {
      throw new Error('LifeTrack context is not ready');
    }
    return GlobalContext.abilityContext;
  }
}
