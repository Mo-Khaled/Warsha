import { useState, type FormEvent } from 'react';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { ownerApi, type WorkshopBranchPayload } from '@/features/shared/api';
import { reverseGeocode } from '@/features/shared/reverseGeocode';
import type { WorkingHours, Workshop, WorkshopBranch } from '@/features/shared/types';
import { Card, ErrorState, PageHeader } from './components/common';
import { originFor } from './brandOrigin';
import { queryKeys } from './queryKeys';

export function WorkshopPage() {
  const queryClient = useQueryClient();
  const workshopQuery = useQuery({ queryKey: queryKeys.workshop, queryFn: ownerApi.workshop });
  const brandsQuery = useQuery({ queryKey: queryKeys.brands, queryFn: ownerApi.getBrands });
  const [isEditing, setIsEditing] = useState(false);
  const [brandIds, setBrandIds] = useState<string[]>([]);
  const [servesAllBrands, setServesAllBrands] = useState(false);
  const [coords, setCoords] = useState<{ latitude: number | null; longitude: number | null }>({
    latitude: null,
    longitude: null,
  });
  const [resolvedAddress, setResolvedAddress] = useState<string | null>(null);
  const [locating, setLocating] = useState(false);
  const [locationError, setLocationError] = useState<string | null>(null);

  const update = useMutation({
    mutationFn: ({ workshop, form }: { workshop: Workshop; form: HTMLFormElement }) =>
      ownerApi.updateWorkshop(workshop.id, {
        ...(Object.fromEntries(new FormData(form)) as Pick<Workshop, 'name' | 'description' | 'city' | 'street' | 'mapsUrl'>),
        brandIds,
        servesAllBrands,
        ...(coords.latitude != null && coords.longitude != null ? coords : {}),
      }),
    onSuccess: () => {
      setIsEditing(false);
      void queryClient.invalidateQueries({ queryKey: queryKeys.workshop });
    },
  });
  const hours = useMutation({
    mutationFn: (values: WorkingHours[]) => ownerApi.setWorkingHours(workshopQuery.data!.id, values),
    onSuccess: () => void queryClient.invalidateQueries({ queryKey: queryKeys.workshop }),
  });

  if (workshopQuery.isLoading) {
    return (
      <div className="page">
        <Card className="state">Loading workshop profile…</Card>
      </div>
    );
  }
  if (workshopQuery.isError || !workshopQuery.data) {
    return (
      <div className="page">
        <ErrorState message="We couldn't retrieve your workshop profile." />
      </div>
    );
  }

  const workshop = workshopQuery.data;

  function startEditing() {
    setBrandIds(workshop.brandIds);
    setServesAllBrands(workshop.servesAllBrands);
    setCoords({ latitude: null, longitude: null });
    setResolvedAddress(null);
    setLocationError(null);
    setIsEditing(true);
  }

  function useCurrentLocation() {
    if (!navigator.geolocation) {
      setLocationError('Location is not supported by this browser.');
      return;
    }
    setLocating(true);
    setLocationError(null);
    navigator.geolocation.getCurrentPosition(
      async (position) => {
        const { latitude, longitude } = position.coords;
        setCoords({ latitude, longitude });
        setResolvedAddress(await reverseGeocode(latitude, longitude));
        setLocating(false);
      },
      () => {
        setLocationError('Could not detect your location. Please try again.');
        setLocating(false);
      },
    );
  }

  const workingHoursUnset = workshop.workingHours.length === 0 || workshop.workingHours.every((h) => h.isClosed);

  function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (!servesAllBrands && brandIds.length === 0) return;
    update.mutate({ workshop, form: event.currentTarget });
  }

  const brandSelectionInvalid = isEditing && !servesAllBrands && brandIds.length === 0;

  return (
    <div className="page">
      <PageHeader
        title="Workshop profile"
        description="Keep your listing accurate for customers."
        action={
          <button className="secondary-button" onClick={() => (isEditing ? setIsEditing(false) : startEditing())}>
            {isEditing ? 'Cancel editing' : 'Edit profile'}
          </button>
        }
      />
      {workshop.approvalStatus !== 'APPROVED' && (
        <Card className="notice">
          <strong>Listing status: {workshop.approvalStatus}</strong>
          <p>{workshop.latestApprovalNotes ?? 'Your changes are being reviewed by the Warsha team.'}</p>
        </Card>
      )}
      {(workshop.latitude == null || workshop.longitude == null || !workshop.mapsUrl?.trim()) && (
        <Card className="notice">
          <strong>Location incomplete</strong>
          <p>
            Add your workshop&rsquo;s location and Google Maps link so customers can find you in &ldquo;Nearby&rdquo;
            search.
          </p>
        </Card>
      )}
      {workingHoursUnset && (
        <Card className="notice">
          <strong>Working hours not set</strong>
          <p>Let customers know when you&rsquo;re open so they can book with confidence.</p>
        </Card>
      )}
      <div className="profile-grid">
        <Card>
          <form onSubmit={submit} className="profile-form">
            <FormField label="Workshop name" name="name" initial={workshop.name} disabled={!isEditing} />
            <FormField
              label="Description"
              name="description"
              initial={workshop.description ?? ''}
              disabled={!isEditing}
              multiline
            />
            <div className="form-grid">
              <FormField label="City" name="city" initial={workshop.city ?? ''} disabled={!isEditing} />
              <FormField label="Street address" name="street" initial={workshop.street ?? ''} disabled={!isEditing} />
            </div>
            <FormField label="Google Maps link" name="mapsUrl" initial={workshop.mapsUrl ?? ''} disabled={!isEditing} />
            {isEditing && (
              <div className="form-field">
                <span>Coordinates</span>
                <div className="checkbox-row">
                  <button
                    type="button"
                    className="secondary-button"
                    disabled={locating}
                    onClick={useCurrentLocation}
                  >
                    {locating ? 'Detecting…' : 'Use my current location'}
                  </button>
                  {coords.latitude != null && coords.longitude != null && (
                    <span>{resolvedAddress ?? `${coords.latitude.toFixed(5)}, ${coords.longitude.toFixed(5)}`}</span>
                  )}
                  {coords.latitude == null && workshop.latitude != null && workshop.longitude != null && (
                    <span>
                      Current: {workshop.latitude.toFixed(5)}, {workshop.longitude.toFixed(5)}
                    </span>
                  )}
                </div>
                {locationError && <p className="form-error">{locationError}</p>}
              </div>
            )}
            <BrandsField
              brands={brandsQuery.data ?? []}
              selectedIds={brandIds}
              servesAllBrands={servesAllBrands}
              disabled={!isEditing}
              onBrandsChange={setBrandIds}
              onServesAllBrandsChange={setServesAllBrands}
            />
            {brandSelectionInvalid && (
              <p className="form-error">Select at least one brand, or mark this workshop as serving all brands.</p>
            )}
            {isEditing && (
              <button className="primary-button" disabled={update.isPending || brandSelectionInvalid}>
                {update.isPending ? 'Submitting…' : 'Submit changes'}
              </button>
            )}
          </form>
        </Card>
        <Card>
          <div className="card-heading">
            <div>
              <h3>Listed services</h3>
              <p>Managed by Warsha administration</p>
            </div>
          </div>
          <div className="service-tags">
            {workshop.services.map((service) => (
              <span key={service}>{service}</span>
            ))}
          </div>
          <div className="profile-meta">
            <span>Customer rating</span>
            <strong>{workshop.ratingAverage.toFixed(1)} / 5</strong>
            <span>Reviews</span>
            <strong>{workshop.reviewCount}</strong>
          </div>
        </Card>
      </div>
      <WorkingHoursEditor
        key={workshopQuery.dataUpdatedAt}
        initialHours={workshop.workingHours}
        isSaving={hours.isPending}
        onSave={(values) => hours.mutate(values)}
      />
      <BranchesEditor workshopId={workshop.id} branches={workshop.branches} />
    </div>
  );
}

function FormField({
  label,
  name,
  initial,
  disabled,
  multiline = false,
}: {
  label: string;
  name: string;
  initial: string;
  disabled: boolean;
  multiline?: boolean;
}) {
  return (
    <label className="form-field">
      {label}
      {multiline ? (
        <textarea name={name} defaultValue={initial} disabled={disabled} rows={4} />
      ) : (
        <input name={name} defaultValue={initial} disabled={disabled} />
      )}
    </label>
  );
}

function BrandsField({
  brands,
  selectedIds,
  servesAllBrands,
  disabled,
  onBrandsChange,
  onServesAllBrandsChange,
}: {
  brands: { id: string; name: string }[];
  selectedIds: string[];
  servesAllBrands: boolean;
  disabled: boolean;
  onBrandsChange(ids: string[]): void;
  onServesAllBrandsChange(value: boolean): void;
}) {
  const [originFilter, setOriginFilter] = useState<string>('All');

  function toggleBrand(id: string) {
    onBrandsChange(
      selectedIds.includes(id) ? selectedIds.filter((existing) => existing !== id) : [...selectedIds, id],
    );
  }

  const origins = Array.from(new Set(brands.map((b) => originFor(b.name)))).sort();
  const visibleBrands = originFilter === 'All' ? brands : brands.filter((b) => originFor(b.name) === originFilter);

  return (
    <div className="form-field">
      <span>Car brands this workshop works with</span>
      <label className="checkbox-row">
        <input
          type="checkbox"
          checked={servesAllBrands}
          disabled={disabled}
          onChange={(event) => onServesAllBrandsChange(event.target.checked)}
        />
        General workshop — works with all car brands
      </label>
      {!servesAllBrands && (
        <>
          {origins.length > 1 && (
            <label className="form-field">
              Filter by origin
              <select value={originFilter} onChange={(event) => setOriginFilter(event.target.value)}>
                <option value="All">All</option>
                {origins.map((origin) => (
                  <option key={origin} value={origin}>
                    {origin}
                  </option>
                ))}
              </select>
            </label>
          )}
          <div className="brand-checkbox-grid">
            {visibleBrands.map((brand) => (
              <label className="checkbox-row" key={brand.id}>
                <input
                  type="checkbox"
                  checked={selectedIds.includes(brand.id)}
                  disabled={disabled}
                  onChange={() => toggleBrand(brand.id)}
                />
                {brand.name}
              </label>
            ))}
          </div>
        </>
      )}
    </div>
  );
}

const DAY_NAMES = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

function defaultHours(): WorkingHours[] {
  return DAY_NAMES.map((dayName, i) => ({
    dayOfWeek: i,
    dayName,
    isClosed: i >= 5,
    openTime: '09:00',
    closeTime: '17:00',
  }));
}

function WorkingHoursEditor({
  initialHours,
  isSaving,
  onSave,
}: {
  initialHours: WorkingHours[];
  isSaving: boolean;
  onSave(hours: WorkingHours[]): void;
}) {
  const [hours, setHours] = useState(() => initialHours.length > 0 ? initialHours : defaultHours());

  function update(day: WorkingHours, values: Partial<WorkingHours>) {
    setHours((current) =>
      current.map((entry) => (entry.dayOfWeek === day.dayOfWeek ? { ...entry, ...values } : entry)),
    );
  }

  return (
    <Card className="hours-card">
      <div className="card-heading">
        <div>
          <h3>Working hours</h3>
          <p>Tell customers when your workshop accepts bookings.</p>
        </div>
        <button className="secondary-button" disabled={isSaving} onClick={() => onSave(hours)}>
          {isSaving ? 'Saving…' : 'Save hours'}
        </button>
      </div>
      <div className="hours-list">
        {hours.map((day) => (
          <div className="hours-row" key={day.dayOfWeek}>
            <strong>{day.dayName}</strong>
            <label>
              <input
                type="checkbox"
                checked={!day.isClosed}
                onChange={(event) => update(day, { isClosed: !event.target.checked })}
              />
              Open
            </label>
            <input
              type="time"
              value={day.openTime ?? ''}
              disabled={day.isClosed}
              onChange={(event) => update(day, { openTime: event.target.value })}
            />
            <span>to</span>
            <input
              type="time"
              value={day.closeTime ?? ''}
              disabled={day.isClosed}
              onChange={(event) => update(day, { closeTime: event.target.value })}
            />
          </div>
        ))}
      </div>
    </Card>
  );
}

const emptyBranchForm: WorkshopBranchPayload = {
  name: '',
  city: '',
  street: '',
  postalCode: '',
  landmark: '',
  mapsUrl: '',
  phoneNumber: '',
  latitude: null,
  longitude: null,
};

function BranchesEditor({ workshopId, branches }: { workshopId: string; branches: WorkshopBranch[] }) {
  const queryClient = useQueryClient();
  const [editingId, setEditingId] = useState<string | 'new' | null>(null);
  const [form, setForm] = useState<WorkshopBranchPayload>(emptyBranchForm);
  const [resolvedAddress, setResolvedAddress] = useState<string | null>(null);
  const [locating, setLocating] = useState(false);
  const [locationError, setLocationError] = useState<string | null>(null);

  function startAdding() {
    setForm(emptyBranchForm);
    setResolvedAddress(null);
    setLocationError(null);
    setEditingId('new');
  }

  function startEditing(branch: WorkshopBranch) {
    setForm({
      name: branch.name,
      city: branch.city ?? '',
      street: branch.street ?? '',
      postalCode: branch.postalCode ?? '',
      landmark: branch.landmark ?? '',
      mapsUrl: branch.mapsUrl ?? '',
      phoneNumber: branch.phoneNumber ?? '',
      latitude: branch.latitude ?? null,
      longitude: branch.longitude ?? null,
      isActive: branch.isActive,
    });
    setResolvedAddress(null);
    setLocationError(null);
    setEditingId(branch.id);
  }

  function useCurrentLocation() {
    if (!navigator.geolocation) {
      setLocationError('Location is not supported by this browser.');
      return;
    }
    setLocating(true);
    setLocationError(null);
    navigator.geolocation.getCurrentPosition(
      async (position) => {
        const { latitude, longitude } = position.coords;
        setForm((current) => ({ ...current, latitude, longitude }));
        setResolvedAddress(await reverseGeocode(latitude, longitude));
        setLocating(false);
      },
      () => {
        setLocationError('Could not detect your location. Please try again.');
        setLocating(false);
      },
    );
  }

  const create = useMutation({
    mutationFn: (payload: WorkshopBranchPayload) => ownerApi.createBranch(workshopId, payload),
    onSuccess: () => {
      setEditingId(null);
      void queryClient.invalidateQueries({ queryKey: queryKeys.workshop });
    },
  });
  const update = useMutation({
    mutationFn: ({ branchId, payload }: { branchId: string; payload: WorkshopBranchPayload }) =>
      ownerApi.updateBranch(workshopId, branchId, payload),
    onSuccess: () => {
      setEditingId(null);
      void queryClient.invalidateQueries({ queryKey: queryKeys.workshop });
    },
  });
  const remove = useMutation({
    mutationFn: (branchId: string) => ownerApi.deleteBranch(workshopId, branchId),
    onSuccess: () => void queryClient.invalidateQueries({ queryKey: queryKeys.workshop }),
  });

  function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (editingId === 'new') {
      create.mutate(form);
    } else if (editingId) {
      update.mutate({ branchId: editingId, payload: form });
    }
  }

  const isSaving = create.isPending || update.isPending;

  return (
    <Card className="hours-card">
      <div className="card-heading">
        <div>
          <h3>Branches</h3>
          <p>Add extra locations so nearby customers can find the closest one.</p>
        </div>
        {editingId === null && (
          <button className="secondary-button" onClick={startAdding}>
            Add branch
          </button>
        )}
      </div>
      <div className="hours-list">
        {branches.length === 0 && editingId === null && <p className="muted">No branches added yet.</p>}
        {branches.map((branch) =>
          editingId === branch.id ? (
            <BranchForm
              key={branch.id}
              form={form}
              setForm={setForm}
              locating={locating}
              locationError={locationError}
              resolvedAddress={resolvedAddress}
              onUseCurrentLocation={useCurrentLocation}
              onCancel={() => setEditingId(null)}
              onSubmit={submit}
              isSaving={isSaving}
              showActiveToggle
            />
          ) : (
            <div className="review" key={branch.id}>
              <div className="review-head">
                <div>
                  <strong>
                    {branch.name} {!branch.isActive && <span className="status suspended">Inactive</span>}
                  </strong>
                  <span className="muted">
                    {[branch.street, branch.city].filter(Boolean).join(', ') || 'No address set'}
                    {branch.phoneNumber ? ` · ${branch.phoneNumber}` : ''}
                  </span>
                </div>
                <div className="row-actions">
                  <button className="secondary-button" onClick={() => startEditing(branch)}>
                    Edit
                  </button>
                  <button
                    className="secondary-button"
                    disabled={remove.isPending}
                    onClick={() => remove.mutate(branch.id)}
                  >
                    Delete
                  </button>
                </div>
              </div>
            </div>
          ),
        )}
        {editingId === 'new' && (
          <BranchForm
            form={form}
            setForm={setForm}
            locating={locating}
            locationError={locationError}
            resolvedAddress={resolvedAddress}
            onUseCurrentLocation={useCurrentLocation}
            onCancel={() => setEditingId(null)}
            onSubmit={submit}
            isSaving={isSaving}
            showActiveToggle={false}
          />
        )}
      </div>
    </Card>
  );
}

function BranchForm({
  form,
  setForm,
  locating,
  locationError,
  resolvedAddress,
  onUseCurrentLocation,
  onCancel,
  onSubmit,
  isSaving,
  showActiveToggle,
}: {
  form: WorkshopBranchPayload;
  setForm(update: (current: WorkshopBranchPayload) => WorkshopBranchPayload): void;
  locating: boolean;
  locationError: string | null;
  resolvedAddress: string | null;
  onUseCurrentLocation(): void;
  onCancel(): void;
  onSubmit(event: FormEvent<HTMLFormElement>): void;
  isSaving: boolean;
  showActiveToggle: boolean;
}) {
  function setField<K extends keyof WorkshopBranchPayload>(key: K, value: WorkshopBranchPayload[K]) {
    setForm((current) => ({ ...current, [key]: value }));
  }

  return (
    <form onSubmit={onSubmit} className="profile-form" style={{ padding: '12px 0' }}>
      <div className="form-grid">
        <label className="form-field">
          Branch name
          <input value={form.name ?? ''} onChange={(event) => setField('name', event.target.value)} required />
        </label>
        <label className="form-field">
          Phone
          <input
            value={form.phoneNumber ?? ''}
            onChange={(event) => setField('phoneNumber', event.target.value)}
            required
          />
        </label>
      </div>
      <div className="form-grid">
        <label className="form-field">
          City
          <input value={form.city ?? ''} onChange={(event) => setField('city', event.target.value)} />
        </label>
        <label className="form-field">
          Street
          <input value={form.street ?? ''} onChange={(event) => setField('street', event.target.value)} />
        </label>
      </div>
      <label className="form-field">
        Landmark (optional)
        <input value={form.landmark ?? ''} onChange={(event) => setField('landmark', event.target.value)} />
      </label>
      <label className="form-field">
        Google Maps link (optional)
        <input value={form.mapsUrl ?? ''} onChange={(event) => setField('mapsUrl', event.target.value)} />
      </label>
      <div className="form-field">
        <span>Coordinates</span>
        <div className="checkbox-row">
          <button type="button" className="secondary-button" disabled={locating} onClick={onUseCurrentLocation}>
            {locating ? 'Detecting…' : 'Use my current location'}
          </button>
          {form.latitude != null && form.longitude != null && (
            <span>{resolvedAddress ?? `${form.latitude.toFixed(5)}, ${form.longitude.toFixed(5)}`}</span>
          )}
        </div>
        {locationError && <p className="form-error">{locationError}</p>}
      </div>
      {showActiveToggle && (
        <label className="checkbox-row">
          <input
            type="checkbox"
            checked={form.isActive ?? true}
            onChange={(event) => setField('isActive', event.target.checked)}
          />
          Active (visible to customers)
        </label>
      )}
      <div className="row-actions">
        <button type="button" className="secondary-button" onClick={onCancel} disabled={isSaving}>
          Cancel
        </button>
        <button className="primary-button" disabled={isSaving}>
          {isSaving ? 'Saving…' : 'Save branch'}
        </button>
      </div>
    </form>
  );
}
