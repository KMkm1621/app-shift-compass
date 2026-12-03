'use client';

import Link from 'next/link';
import { useMemo } from 'react';

import { AreaChart, DonutChart } from '../components/admin/charts';
import { ActivityList, Card, PageHeader, StatCard } from '../components/admin/ui';
import { useCount, useDailyCounts, useRecent } from '../lib/admin/data';

export default function DashboardPage() {
  const title = useMemo(
    () =>
      new Date().toLocaleDateString('de-DE', {
        weekday: 'long',
        day: 'numeric',
        month: 'long',
      }),
    [],
  );

  const sinceToday = useMemo(() => {
    const d = new Date();
    d.setHours(0, 0, 0, 0);
    return d;
  }, []);

  const people = useCount('profiles');
  const stampsToday = useCount('time_stamps', { since: sinceToday });
  const openFaults = useCount('faults', { eq: { status: 'offen' } });
  const running = useCount('machines', { eq: { status: 'Läuft' } });
  const maintenance = useCount('machines', { eq: { status: 'Wartung' } });
  const broken = useCount('machines', { eq: { status: 'Störung' } });
  const stampDays = useDailyCounts('time_stamps', { days: 30 });
  const chartData = Array.isArray(stampDays.data) ? stampDays.data : [];
  const trend = chartData.length > 1 ? chartData.map((d) => Number(d.value) || 0) : null;
  const recentFaults = useRecent('faults', {
    limit: 5,
    select: 'id, title, machine_name, priority, opened_at, created_at',
  });
  const recentStamps = useRecent('time_stamps', {
    limit: 5,
    select: 'id, kind, stamped_at, created_at, user_id',
  });

  const machineSlices = [
    { label: 'Läuft', value: Number(running.data) || 0, tone: 'success' as const },
    { label: 'Wartung', value: Number(maintenance.data) || 0, tone: 'warning' as const },
    { label: 'Störung', value: Number(broken.data) || 0, tone: 'danger' as const },
  ];
  const machineLoading = running.loading || maintenance.loading || broken.loading;

  const activityItems = [
    ...(recentFaults.data ?? []).map((row) => ({
      id: `f-${String(row.id ?? '')}`,
      title:
        typeof row.title === 'string' && row.title ? row.title : 'Störung',
      meta:
        typeof row.machine_name === 'string'
          ? `Störung · ${row.machine_name}`
          : 'Störung',
      time:
        typeof row.opened_at === 'string'
          ? row.opened_at
          : typeof row.created_at === 'string'
            ? row.created_at
            : null,
      href: '/faults/',
    })),
    ...(recentStamps.data ?? []).map((row) => ({
      id: `s-${String(row.id ?? '')}`,
      title:
        typeof row.kind === 'string' && row.kind
          ? row.kind === 'kommen' || row.kind === 'Kommen'
            ? 'Kommen'
            : row.kind === 'gehen' || row.kind === 'Gehen'
              ? 'Gehen'
              : String(row.kind)
          : 'Stempel',
      meta: 'Zeiterfassung',
      time:
        typeof row.stamped_at === 'string'
          ? row.stamped_at
          : typeof row.created_at === 'string'
            ? row.created_at
            : null,
      href: '/time-stamps/',
    })),
  ]
    .sort((a, b) => {
      const ta = a.time ? Date.parse(a.time) : 0;
      const tb = b.time ? Date.parse(b.time) : 0;
      return tb - ta;
    })
    .slice(0, 8);

  return (
    <>
      <PageHeader
        title={title}
        description="SchichtZeit — Stempel, Störungen und Maschinen wie in der App."
      />
      <div className="adm-stat-grid">
        <StatCard
          label="Personen"
          icon="users"
          value={people.data}
          trend={trend}
          loading={people.loading}
          error={Boolean(people.error)}
          href="/users/"
        />
        <StatCard
          label="Stempel heute"
          icon="clock"
          value={stampsToday.data}
          trend={trend}
          loading={stampsToday.loading}
          error={Boolean(stampsToday.error)}
          href="/time-stamps/"
        />
        <StatCard
          label="Offene Störungen"
          icon="alert"
          value={openFaults.data}
          trend={trend}
          loading={openFaults.loading}
          error={Boolean(openFaults.error)}
          href="/faults/"
        />
        <StatCard
          label="Maschinen läuft"
          icon="box"
          value={running.data}
          trend={trend}
          loading={running.loading}
          error={Boolean(running.error)}
          href="/machines/"
        />
      </div>
      <div className="adm-dash-grid">
        <Card
          title="Aktuelle Ereignisse"
          description="Neueste Störungen und Stempel"
          actions={
            <Link href="/faults/" className="adm-btn adm-btn-ghost adm-btn-sm">
              Alle Störungen
            </Link>
          }
        >
          <ActivityList
            loading={recentFaults.loading || recentStamps.loading}
            empty="Noch keine Ereignisse."
            items={activityItems}
          />
        </Card>
        <Card title="Maschinenstatus" description="Anteil nach Zustand">
          <DonutChart
            loading={machineLoading}
            label="Maschinen nach Status"
            data={machineSlices}
          />
        </Card>
      </div>
      <Card title="Stempel pro Tag" description="Letzte 30 Tage">
        <AreaChart
          data={chartData}
          label="Stempel pro Tag, letzte 30 Tage"
          loading={stampDays.loading}
        />
      </Card>
    </>
  );
}
