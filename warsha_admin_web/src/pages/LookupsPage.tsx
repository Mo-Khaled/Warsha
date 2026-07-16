import { useState } from 'react';
import { Car, Palette, Settings2, Wrench, LayoutGrid, ArrowRight, Bell, Tag, Image } from 'lucide-react';
import type { LucideIcon } from 'lucide-react';
import { useNavigate } from 'react-router';
import { AdminTopbar } from '@/components/layout/AdminTopbar';
import { AdminCard } from '@/components/ui/AdminCard';
import { SearchInput } from '@/components/ui/SearchInput';
import { EmptyState } from '@/components/ui/EmptyState';
import { Skeleton } from '@/components/ui/Skeleton';
import { C } from '@/components/ui/tokens';
import {
  useAdminBrands, useModelsCount, useAdminColors,
  useAdminTransmissionTypes, useAdminReminderTypes,
  useAdminVehiclePhotos,
} from '@/hooks/useLookups';
import { useServices, useServiceCategories } from '@/hooks/useServices';

// ─── Lookup card config ───────────────────────────────────────────────────────

interface LookupCard {
  id:          string;
  name:        string;
  description: string;
  count:       number | undefined;
  isError:     boolean;
  unit:        string;
  icon:        LucideIcon;
  tint:        string;
  bg:          string;
  path:        string;
}

// ─── Component ────────────────────────────────────────────────────────────────

export function LookupsPage() {
  const navigate = useNavigate();
  const [query, setQuery] = useState('');

  const brands       = useAdminBrands();
  const modelsCount  = useModelsCount();
  const colors       = useAdminColors();
  const transmission = useAdminTransmissionTypes();
  const reminders    = useAdminReminderTypes();
  const services     = useServices();
  const categories   = useServiceCategories();
  const vehiclePhotos = useAdminVehiclePhotos(1, 1);

  const LOOKUPS: LookupCard[] = [
    {
      id: 'brands', name: 'Brands', unit: 'brands', count: brands.data?.length, isError: brands.isError, path: '/admin/lookups/brands',
      description: 'Vehicle manufacturers available for selection when registering a car.',
      icon: Car,      tint: C.accent,   bg: C.accentBg,
    },
    {
      id: 'models', name: 'Models', unit: 'models', count: modelsCount.data, isError: modelsCount.isError, path: '/admin/lookups/brands',
      description: 'Models grouped under each brand, filtered dynamically on selection.',
      icon: Car,      tint: '#7C3AED',  bg: '#F5F3FF',
    },
    {
      id: 'vehicle-photos', name: 'Vehicle Photos', unit: 'vehicles', count: vehiclePhotos.data?.totalCount, isError: vehiclePhotos.isError, path: '/admin/lookups/vehicle-photos',
      description: 'Customer-uploaded vehicle photos that admins can replace or remove.',
      icon: Image, tint: '#0EA5E9', bg: '#F0F9FF',
    },
    {
      id: 'colors', name: 'Vehicle Colors', unit: 'colors', count: colors.data?.length, isError: colors.isError, path: '/admin/lookups/colors',
      description: 'Color options shown with a swatch when customers register a vehicle.',
      icon: Palette,  tint: '#EC4899',  bg: '#FDF2F8',
    },
    {
      id: 'transmission', name: 'Transmission Types', unit: 'types', count: transmission.data?.length, isError: transmission.isError, path: '/admin/lookups/transmission',
      description: 'Drivetrain options including Automatic and Manual transmissions.',
      icon: Settings2, tint: C.success, bg: C.successBg,
    },
    {
      id: 'reminders', name: 'Reminder Types', unit: 'types', count: reminders.data?.length, isError: reminders.isError, path: '/admin/lookups/reminders',
      description: 'Service reminder categories shown to customers, e.g. Oil Change Due.',
      icon: Bell,     tint: '#F59E0B',  bg: '#FFFBEB',
    },
    {
      id: 'categories', name: 'Service Categories', unit: 'categories', count: categories.data?.length, isError: categories.isError, path: '/admin/lookups/categories',
      description: 'Top-level groupings that services are organized under, e.g. Engine, Brakes.',
      icon: Tag,      tint: '#7C3AED',  bg: '#F5F3FF',
    },
    {
      id: 'services', name: 'Services', unit: 'services', count: services.data?.length, isError: services.isError, path: '/admin/services',
      description: 'Individual workshop services grouped by service category.',
      icon: Wrench,   tint: '#0EA5E9',  bg: '#F0F9FF',
    },
  ];

  const filtered = LOOKUPS.filter(
    (l) =>
      !query ||
      l.name.toLowerCase().includes(query.toLowerCase()) ||
      l.description.toLowerCase().includes(query.toLowerCase()),
  );

  return (
    <div className="flex h-full flex-col">
      <AdminTopbar title="Lookups" />

      <div className="flex-1 overflow-y-auto p-8">
        <p style={{ color: C.textSecond, fontSize: 14 }}>
          Manage system reference data used throughout Warsha — brands, colors, transmission types, and more.
        </p>

        {/* Search */}
        <div className="mt-5 flex items-center gap-3">
          <SearchInput
            value={query}
            onChange={setQuery}
            placeholder="Search lookup tables…"
            width={280}
          />
          {query && (
            <span style={{ color: C.textMuted, fontSize: 13 }}>
              {filtered.length} result{filtered.length !== 1 ? 's' : ''}
            </span>
          )}
        </div>

        {/* Empty state */}
        {filtered.length === 0 ? (
          <div className="mt-8">
            <EmptyState
              icon={<LayoutGrid size={28} color={C.textMuted} strokeWidth={2} />}
              heading="No results"
              body="Try a different search term."
              action={
                <button
                  onClick={() => setQuery('')}
                  style={{ color: C.accent, fontSize: 14, fontWeight: 600 }}
                >
                  Clear search
                </button>
              }
            />
          </div>
        ) : (
          /* 3×2 card grid */
          <div className="mt-5 grid grid-cols-3 gap-5">
            {filtered.map((l) => {
              const Icon = l.icon;
              return (
                <AdminCard key={l.id}>
                  <div className="flex flex-col p-5">
                    {/* Icon + count badge */}
                    <div className="flex items-start justify-between">
                      <span
                        className="flex h-11 w-11 items-center justify-center rounded-xl"
                        style={{ backgroundColor: l.bg }}
                      >
                        <Icon size={21} color={l.tint} strokeWidth={2} />
                      </span>
                      <span
                        className="flex items-center rounded-full px-2.5 py-1"
                        style={{
                          backgroundColor: l.isError ? C.errorBg : C.borderLight,
                          color: l.isError ? C.error : C.textSecond,
                          fontSize: 12,
                          fontWeight: 600,
                        }}
                      >
                        {l.isError ? (
                          '— unavailable'
                        ) : l.count === undefined ? (
                          <Skeleton w={40} h={12} />
                        ) : (
                          `${l.count.toLocaleString()} ${l.unit}`
                        )}
                      </span>
                    </div>

                    {/* Text */}
                    <h3 className="mt-4" style={{ color: C.text, fontSize: 16, fontWeight: 700 }}>
                      {l.name}
                    </h3>
                    <p
                      className="mt-1.5 flex-1"
                      style={{ color: C.textSecond, fontSize: 13, lineHeight: 1.55 }}
                    >
                      {l.description}
                    </p>

                    {/* Divider + Manage button */}
                    <div className="my-4 h-px" style={{ backgroundColor: C.border }} />
                    <button
                      onClick={() => navigate(l.path)}
                      className="flex items-center gap-1.5 self-start rounded-lg border px-3.5 py-2 transition-colors hover:bg-[#EFF4FF]"
                      style={{ borderColor: C.accent }}
                    >
                      <span style={{ color: C.accent, fontSize: 13, fontWeight: 600 }}>Manage</span>
                      <ArrowRight size={13} color={C.accent} strokeWidth={2.4} />
                    </button>
                  </div>
                </AdminCard>
              );
            })}
          </div>
        )}
      </div>
    </div>
  );
}
