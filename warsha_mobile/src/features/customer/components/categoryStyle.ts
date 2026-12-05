/**
 * Icon and colour per service category, keyed by the lookup's English name.
 * The eight category colours appear on the Services tiles and service icons.
 */
import { ArrowsDownUp, Disc, Drop, Engine, Lightning, ListMagnifyingGlass, Snowflake, Tire, Wrench } from '@/components/ui/icons';
import type { AppIcon } from '@/components/ui/Icon';
import type { ColorScheme } from '@/theme/tokens';
import { categoryColors } from '@/theme/tokens';

const CATEGORY_ICON: Record<string, AppIcon> = {
  maintenance: Drop,
  engine: Engine,
  brakes: Disc,
  tires: Tire,
  electrical: Lightning,
  ac: Snowflake,
  suspension: ArrowsDownUp,
  inspection: ListMagnifyingGlass,
};

export function categoryStyle(name: string | null | undefined, scheme: ColorScheme): { icon: AppIcon; color?: string } {
  const key = (name ?? '').trim().toLowerCase();
  const palette: Record<string, string> = categoryColors[scheme];
  return { icon: CATEGORY_ICON[key] ?? Wrench, color: palette[key] };
}
