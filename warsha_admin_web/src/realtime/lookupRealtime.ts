import { HubConnectionBuilder, LogLevel } from '@microsoft/signalr';
import type { QueryClient } from '@tanstack/react-query';
import { API_BASE_URL } from '@/api/client';

interface LookupChangedEvent {
  type: string;
  action: string;
  entityId: string;
  parentId?: string | null;
  occurredAtUtc?: string;
}

export function startLookupRealtimeSync(queryClient: QueryClient): void {
  const connection = new HubConnectionBuilder()
    .withUrl(`${API_BASE_URL.replace(/\/api\/?$/i, '')}/hubs/lookups`)
    .withAutomaticReconnect([2000, 5000, 10000, 30000])
    .configureLogging(LogLevel.Warning)
    .build();

  connection.on('LookupChanged', (event: LookupChangedEvent) => {
    invalidateLookupQueries(queryClient, event);
  });

  const start = connection.start.bind(connection);
  connection.onclose(() => void startConnection(start));
  void startConnection(start);
}

function invalidateLookupQueries(queryClient: QueryClient, event: LookupChangedEvent): void {
  switch (event.type) {
    case 'brands':
      void queryClient.invalidateQueries({ queryKey: ['admin-brands'] });
      void queryClient.invalidateQueries({ queryKey: ['admin-models'] });
      break;
    case 'models':
      if (event.parentId) {
        void queryClient.invalidateQueries({ queryKey: ['admin-models', event.parentId] });
      } else {
        void queryClient.invalidateQueries({ queryKey: ['admin-models'] });
      }
      break;
    case 'colors':
      void queryClient.invalidateQueries({ queryKey: ['admin-colors'] });
      break;
    case 'transmissionTypes':
      void queryClient.invalidateQueries({ queryKey: ['admin-transmission-types'] });
      break;
    case 'reminderTypes':
      void queryClient.invalidateQueries({ queryKey: ['admin-reminder-types'] });
      break;
    case 'serviceCategories':
    case 'services':
      void queryClient.invalidateQueries({ queryKey: ['admin-services'] });
      void queryClient.invalidateQueries({ queryKey: ['service-categories'] });
      break;
  }
}

async function startConnection(start: () => Promise<void>): Promise<void> {
  try {
    await start();
  } catch {
    window.setTimeout(() => void startConnection(start), 5000);
  }
}
