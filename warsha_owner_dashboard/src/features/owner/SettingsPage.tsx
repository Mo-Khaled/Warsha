import { useQuery } from '@tanstack/react-query';
import { ExternalLink } from 'lucide-react';
import { ownerApi } from '@/features/shared/api';
import { Card, PageHeader, Status } from './components/common';
import { AvailabilityToggle } from './components/AvailabilityToggle';
import { queryKeys } from './queryKeys';

export function SettingsPage() {
  const { data: workshop } = useQuery({ queryKey: queryKeys.workshop, queryFn: ownerApi.workshop });

  return (
    <div className="page">
      <PageHeader title="Settings" description="Manage the operational controls for your workshop." />
      {workshop && (
        <Card>
          <div className="setting-row">
            <div>
              <strong>Booking availability</strong>
              <p>
                {workshop.isOpen
                  ? 'Your workshop is accepting new requests.'
                  : 'Booking requests are currently paused.'}
              </p>
            </div>
            <AvailabilityToggle workshop={workshop} />
          </div>
          <div className="setting-row">
            <div>
              <strong>Public listing</strong>
              <p>{workshop.isActive ? 'Your listing is active.' : 'Your listing is currently inactive.'}</p>
            </div>
            <Status value={workshop.approvalStatus} />
          </div>
          <div className="setting-row">
            <div>
              <strong>Maps location</strong>
              <p>Open the public location configured for your workshop.</p>
            </div>
            {workshop.mapsUrl ? (
              <a className="secondary-button" href={workshop.mapsUrl} target="_blank" rel="noreferrer">
                Open map <ExternalLink size={15} />
              </a>
            ) : (
              <span className="muted">Not configured</span>
            )}
          </div>
        </Card>
      )}
    </div>
  );
}
