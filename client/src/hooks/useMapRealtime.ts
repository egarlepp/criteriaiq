/**
 * Real-time MAP Updates Hook
 * Listens for WebSocket events related to MAP changes and triggers data refreshes
 */
import { useEffect, useCallback } from 'react';
import { useQueryClient, type QueryClient } from '@tanstack/react-query';
import { invalidateProjectJourney } from '@/components/value-journey/use-value-journey';
import { customerActionsKey } from '@/lib/customer-actions';
import { WebSocketManager } from '@/lib/websocket-manager';
import { useWebSocket } from './useWebSocket';

interface MapUpdateEvent {
  type: 'map_update';
  action: 'created' | 'updated' | 'deleted' | 'status_changed' | 'cascade_complete';
  targetType: 'map_phase' | 'map_step' | 'map_task' | 'map_project';
  targetId: string;
  projectId: string;
  userId: string;
  data: any;
  timestamp: string;
}

interface UseMapRealtimeOptions {
  projectId?: string | null;
  onUpdate?: (event: MapUpdateEvent) => void;
}

// Debounce timers map to prevent rapid successive invalidations per project
const invalidationTimers = new Map<string, NodeJS.Timeout>();

// Event deduplication: Track processed events to prevent duplicate handling
const processedEvents = new Set<string>();
const eventCleanupTimers = new Map<string, NodeJS.Timeout>();

// Generate unique fingerprint for event deduplication
// Includes hookProjectId to scope deduplication per hook instance (global vs project-specific)
function getEventFingerprint(event: MapUpdateEvent, hookProjectId?: string | null): string {
  const scope = hookProjectId ?? 'GLOBAL';
  return `${event.type}-${event.action}-${event.targetType}-${event.targetId}-${event.timestamp}-${scope}`;
}

/** Everything on screen that is worked out from a project's MAP. */
function invalidateMapQueries(queryClient: QueryClient, projectId: string) {
  void queryClient.invalidateQueries({ queryKey: ['/api/projects', projectId, 'map'] });
  void queryClient.invalidateQueries({ queryKey: ['project-activities', projectId] });
  void queryClient.invalidateQueries({ queryKey: ['map-analytics', projectId] });
  void queryClient.invalidateQueries({ queryKey: ['map-assignment-analytics', projectId] });
  void queryClient.invalidateQueries({ queryKey: customerActionsKey('projects', projectId) });
  void queryClient.invalidateQueries({ queryKey: ['/api/customer-actions'] });
  invalidateProjectJourney(queryClient, projectId);
}

export function useMapRealtime({ projectId, onUpdate }: UseMapRealtimeOptions = {}) {
  const queryClient = useQueryClient();
  const { isConnected } = useWebSocket();

  const handleMapUpdate = useCallback((event: MapUpdateEvent) => {
    // If projectId is specified, only handle updates for that project
    // IMPORTANT: This filter must run BEFORE deduplication to prevent cross-project event blocking
    if (projectId && event.projectId !== projectId) {
      return;
    }

    // Generate unique fingerprint for this event (scoped by hook's projectId context)
    const fingerprint = getEventFingerprint(event, projectId);
    
    // Check if event already processed (deduplication)
    if (processedEvents.has(fingerprint)) {
      console.log('⚠️ Blocked duplicate MAP event:', fingerprint);
      return;
    }
    
    // Mark event as processed
    processedEvents.add(fingerprint);
    console.log('✅ Processing MAP real-time update:', event);
    
    // Schedule cleanup of this event fingerprint after 5 seconds
    const cleanupTimer = setTimeout(() => {
      processedEvents.delete(fingerprint);
      eventCleanupTimers.delete(fingerprint);
    }, 5000);
    eventCleanupTimers.set(fingerprint, cleanupTimer);

    // One refresh per project, 100ms after its last event
    if (event.projectId) {
      const pending = invalidationTimers.get(event.projectId);
      if (pending) clearTimeout(pending);

      const timer = setTimeout(() => {
        invalidateMapQueries(queryClient, event.projectId);
        invalidationTimers.delete(event.projectId);
      }, 100);

      invalidationTimers.set(event.projectId, timer);
    }

    // Call the optional update callback
    if (onUpdate) {
      onUpdate(event);
    }
  }, [projectId, queryClient, onUpdate]);

  // Listens on the connection itself: useWebSocket's lastMessage keeps only the
  // newest message, so an update followed at once by another message is lost.
  useEffect(() => {
    const wsManager = WebSocketManager.getInstance();
    wsManager.on('map_update', handleMapUpdate);
    return () => wsManager.off('map_update', handleMapUpdate);
  }, [handleMapUpdate]);

  return {
    isConnected,
    handleMapUpdate
  };
}

/**
 * Hook specifically for MAP activity timeline real-time updates
 */
export function useMapActivityRealtime(projectId?: string | null) {
  const queryClient = useQueryClient();

  return useMapRealtime({
    projectId,
    onUpdate: (event) => {
      // Specifically invalidate activity queries for timeline updates
      if (event.projectId) {
        queryClient.invalidateQueries({ 
          queryKey: ['project-activities', event.projectId] 
        });
      }
    }
  });
}

/**
 * Hook for MAP dashboard real-time updates
 */
export function useMapDashboardRealtime() {
  const queryClient = useQueryClient();

  return useMapRealtime({
    onUpdate: (event) => {
      // Invalidate dashboard-related queries
      queryClient.invalidateQueries({ queryKey: ['map-dashboard'] });
      queryClient.invalidateQueries({ queryKey: ['dashboard-stats'] });
    }
  });
}
