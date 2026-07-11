import { useState, type FormEvent } from 'react';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { ownerApi } from '@/features/shared/api';
import type { WorkingHours, Workshop } from '@/features/shared/types';
import { Card, ErrorState, PageHeader } from './components/common';
import { queryKeys } from './queryKeys';

export function WorkshopPage() {
  const queryClient = useQueryClient();
  const workshopQuery = useQuery({ queryKey: queryKeys.workshop, queryFn: ownerApi.workshop });
  const [isEditing, setIsEditing] = useState(false);

  const update = useMutation({
    mutationFn: ({ workshop, form }: { workshop: Workshop; form: HTMLFormElement }) =>
      ownerApi.updateWorkshop(
        workshop.id,
        Object.fromEntries(new FormData(form)) as Pick<Workshop, 'name' | 'description' | 'city' | 'street' | 'mapsUrl'>,
      ),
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

  function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    update.mutate({ workshop, form: event.currentTarget });
  }

  return (
    <div className="page">
      <PageHeader
        title="Workshop profile"
        description="Keep your listing accurate for customers."
        action={
          <button className="secondary-button" onClick={() => setIsEditing((value) => !value)}>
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
              <button className="primary-button" disabled={update.isPending}>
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
        initialHours={workshop.workingHours}
        isSaving={hours.isPending}
        onSave={(values) => hours.mutate(values)}
      />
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

function WorkingHoursEditor({
  initialHours,
  isSaving,
  onSave,
}: {
  initialHours: WorkingHours[];
  isSaving: boolean;
  onSave(hours: WorkingHours[]): void;
}) {
  const [hours, setHours] = useState(initialHours);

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
