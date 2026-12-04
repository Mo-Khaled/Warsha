/** Port of warsha_app/lib/core/utils/haptics.dart. Fire-and-forget. */
import * as Haptics from 'expo-haptics';

const ignore = () => undefined;

export const haptics = {
  light: () => void Haptics.impactAsync(Haptics.ImpactFeedbackStyle.Light).catch(ignore),
  medium: () => void Haptics.impactAsync(Haptics.ImpactFeedbackStyle.Medium).catch(ignore),
  selection: () => void Haptics.selectionAsync().catch(ignore),
};
