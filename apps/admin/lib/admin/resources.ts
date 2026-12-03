import type { Option, Resource } from './types';

const MACHINE_STATUS: Option[] = [
  { value: 'Läuft', label: 'Läuft', tone: 'success' },
  { value: 'Wartung', label: 'Wartung', tone: 'warning' },
  { value: 'Störung', label: 'Störung', tone: 'danger' },
];

const SHIFT: Option[] = [
  { value: 'Früh', label: 'Früh', tone: 'success' },
  { value: 'Spät', label: 'Spät', tone: 'info' },
  { value: 'Nacht', label: 'Nacht', tone: 'warning' },
];

const STAMP_KIND: Option[] = [
  { value: 'kommen', label: 'Kommen', tone: 'success' },
  { value: 'gehen', label: 'Gehen', tone: 'info' },
  { value: 'pause_start', label: 'Pause Start', tone: 'warning' },
  { value: 'pause_ende', label: 'Pause Ende', tone: 'warning' },
];

const REPORT_STATUS: Option[] = [
  { value: 'Offen', label: 'Offen', tone: 'warning' },
  { value: 'Eingereicht', label: 'Eingereicht', tone: 'info' },
  { value: 'Geprüft', label: 'Geprüft', tone: 'success' },
];

const FAULT_PRIORITY: Option[] = [
  { value: 'Niedrig', label: 'Niedrig', tone: 'info' },
  { value: 'Mittel', label: 'Mittel', tone: 'warning' },
  { value: 'Hoch', label: 'Hoch', tone: 'danger' },
];

const FAULT_STATUS: Option[] = [
  { value: 'offen', label: 'Offen', tone: 'danger' },
  { value: 'in_arbeit', label: 'In Arbeit', tone: 'warning' },
  { value: 'geschlossen', label: 'Geschlossen', tone: 'success' },
];

export const timeStamps: Resource = {
  table: 'time_stamps',
  label: 'Stempel',
  plural: 'Stempelzeiten',
  description: 'Kommen, Gehen und Pausen der Belegschaft.',
  icon: 'clock',
  titleColumn: 'label',
  columns: [
    { key: 'label', label: 'Eintrag', sortable: true },
    { key: 'kind', label: 'Art', format: 'badge', options: STAMP_KIND },
    {
      key: 'user_id',
      label: 'Person',
      format: 'relation',
      relation: { table: 'profiles', labelColumn: 'email' },
      hideOnMobile: true,
    },
    { key: 'stamped_at', label: 'Zeit', format: 'datetime', sortable: true },
  ],
  fields: [
    { key: 'label', label: 'Bezeichnung', type: 'text', required: true },
    { key: 'kind', label: 'Art', type: 'select', options: STAMP_KIND, required: true, defaultValue: 'kommen' },
    { key: 'user_id', label: 'Person', type: 'relation', relation: { table: 'profiles', labelColumn: 'email' } },
    { key: 'stamped_at', label: 'Zeitpunkt', type: 'datetime', required: true },
    { key: 'note', label: 'Notiz', type: 'textarea', span: 2 },
  ],
  search: ['label', 'note'],
  filters: [{ key: 'kind', label: 'Art', options: STAMP_KIND }],
  defaultSort: { key: 'stamped_at', ascending: false },
  exportCsv: true,
};

export const machines: Resource = {
  table: 'machines',
  label: 'Maschine',
  plural: 'Maschinen',
  description: 'Anlagen in den Hallen.',
  icon: 'box',
  titleColumn: 'name',
  columns: [
    { key: 'photo_url', label: '', format: 'image', width: '56px' },
    { key: 'name', label: 'Name', sortable: true },
    { key: 'hall', label: 'Halle', hideOnMobile: true },
    { key: 'status', label: 'Status', format: 'badge', options: MACHINE_STATUS },
    { key: 'operator_name', label: 'Bedienung', hideOnMobile: true },
    { key: 'uptime', label: 'Verfügbarkeit', format: 'percent', sortable: true },
  ],
  fields: [
    { key: 'name', label: 'Name', type: 'text', required: true },
    { key: 'code', label: 'Code', type: 'text' },
    { key: 'hall', label: 'Halle', type: 'text' },
    { key: 'status', label: 'Status', type: 'select', options: MACHINE_STATUS, required: true, defaultValue: 'Läuft' },
    { key: 'operator_name', label: 'Bedienung', type: 'text' },
    { key: 'uptime', label: 'Verfügbarkeit (0–1)', type: 'number', min: 0, step: 0.01, required: true, defaultValue: 0 },
    { key: 'photo_url', label: 'Foto', type: 'image', bucket: 'schicht-images', folder: 'machines', span: 2 },
  ],
  search: ['name', 'hall', 'operator_name', 'code'],
  filters: [{ key: 'status', label: 'Status', options: MACHINE_STATUS }],
  defaultSort: { key: 'name', ascending: true },
  exportCsv: true,
};

export const productionLines: Resource = {
  table: 'production_lines',
  label: 'Linie',
  plural: 'Linien',
  description: 'Produktionslinien und Aufträge.',
  icon: 'layers',
  titleColumn: 'name',
  columns: [
    { key: 'photo_url', label: '', format: 'image', width: '56px' },
    { key: 'name', label: 'Linie', sortable: true },
    { key: 'shift', label: 'Schicht', format: 'badge', options: SHIFT },
    { key: 'jobs', label: 'Aufträge', format: 'number', sortable: true },
  ],
  fields: [
    { key: 'name', label: 'Name', type: 'text', required: true },
    { key: 'shift', label: 'Schicht', type: 'select', options: SHIFT, required: true, defaultValue: 'Früh' },
    { key: 'jobs', label: 'Aufträge', type: 'number', min: 0, step: 1, required: true, defaultValue: 0 },
    { key: 'photo_url', label: 'Foto', type: 'image', bucket: 'schicht-images', folder: 'lines', span: 2 },
  ],
  search: ['name'],
  filters: [{ key: 'shift', label: 'Schicht', options: SHIFT }],
  defaultSort: { key: 'name', ascending: true },
};

export const shiftSlots: Resource = {
  table: 'shift_slots',
  label: 'Schichtslot',
  plural: 'Schichtplan',
  description: 'Wocheneinsätze der Belegschaft.',
  icon: 'calendar',
  titleColumn: 'day_label',
  columns: [
    { key: 'day_label', label: 'Tag', sortable: true },
    { key: 'shift_label', label: 'Schicht', format: 'badge', options: SHIFT },
    { key: 'time_range', label: 'Zeit' },
    { key: 'mine', label: 'Eigener Slot', format: 'boolean' },
    {
      key: 'user_id',
      label: 'Person',
      format: 'relation',
      relation: { table: 'profiles', labelColumn: 'email' },
      hideOnMobile: true,
    },
  ],
  fields: [
    { key: 'day_label', label: 'Tag', type: 'text', required: true },
    { key: 'shift_label', label: 'Schicht', type: 'select', options: SHIFT, required: true, defaultValue: 'Früh' },
    { key: 'time_range', label: 'Zeitraum', type: 'text' },
    { key: 'starts_on', label: 'Datum', type: 'date' },
    { key: 'mine', label: 'Eigener Slot', type: 'boolean', defaultValue: false },
    { key: 'user_id', label: 'Person', type: 'relation', relation: { table: 'profiles', labelColumn: 'email' } },
  ],
  search: ['day_label', 'time_range'],
  filters: [{ key: 'shift_label', label: 'Schicht', options: SHIFT }],
  defaultSort: { key: 'day_label', ascending: true },
};

export const reports: Resource = {
  table: 'reports',
  label: 'Bericht',
  plural: 'Berichte',
  description: 'Schicht- und Anlagenprotokolle.',
  icon: 'file',
  titleColumn: 'title',
  columns: [
    { key: 'title', label: 'Titel', sortable: true },
    { key: 'meta', label: 'Meta', hideOnMobile: true },
    { key: 'status', label: 'Status', format: 'badge', options: REPORT_STATUS },
    { key: 'created_at', label: 'Erstellt', format: 'relative', sortable: true },
  ],
  fields: [
    { key: 'title', label: 'Titel', type: 'text', required: true },
    { key: 'meta', label: 'Meta', type: 'text' },
    { key: 'status', label: 'Status', type: 'select', options: REPORT_STATUS, required: true, defaultValue: 'Offen' },
  ],
  search: ['title', 'meta'],
  filters: [{ key: 'status', label: 'Status', options: REPORT_STATUS }],
  defaultSort: { key: 'created_at', ascending: false },
};

export const messages: Resource = {
  table: 'messages',
  label: 'Nachricht',
  plural: 'Nachrichten',
  description: 'Mitteilungen an die Belegschaft.',
  icon: 'message',
  titleColumn: 'sender',
  columns: [
    { key: 'sender', label: 'Von', sortable: true },
    { key: 'preview', label: 'Text' },
    { key: 'unread', label: 'Ungelesen', format: 'boolean' },
    { key: 'created_at', label: 'Wann', format: 'relative', sortable: true },
  ],
  fields: [
    { key: 'sender', label: 'Absender', type: 'text', required: true },
    { key: 'preview', label: 'Nachricht', type: 'textarea', required: true, span: 2 },
    { key: 'unread', label: 'Ungelesen', type: 'boolean', defaultValue: true },
    { key: 'user_id', label: 'Empfänger', type: 'relation', relation: { table: 'profiles', labelColumn: 'email' } },
  ],
  search: ['sender', 'preview'],
  filters: [{ key: 'unread', label: 'Ungelesen?', options: [
    { value: 'true', label: 'Ja' },
    { value: 'false', label: 'Nein' },
  ] }],
  defaultSort: { key: 'created_at', ascending: false },
};

export const faults: Resource = {
  table: 'faults',
  label: 'Störung',
  plural: 'Störungen',
  description: 'Offene und geschlossene Störungsmeldungen.',
  icon: 'alert',
  titleColumn: 'title',
  columns: [
    { key: 'photo_url', label: '', format: 'image', width: '56px' },
    { key: 'title', label: 'Titel', sortable: true },
    { key: 'machine_name', label: 'Maschine' },
    { key: 'priority', label: 'Priorität', format: 'badge', options: FAULT_PRIORITY },
    { key: 'status', label: 'Status', format: 'badge', options: FAULT_STATUS },
    { key: 'opened_at', label: 'Seit', format: 'relative', sortable: true, hideOnMobile: true },
  ],
  fields: [
    { key: 'title', label: 'Titel', type: 'text', required: true },
    { key: 'machine_name', label: 'Maschine', type: 'text', required: true },
    { key: 'code', label: 'Code', type: 'text' },
    { key: 'priority', label: 'Priorität', type: 'select', options: FAULT_PRIORITY, required: true, defaultValue: 'Mittel' },
    { key: 'status', label: 'Status', type: 'select', options: FAULT_STATUS, required: true, defaultValue: 'offen' },
    { key: 'description', label: 'Beschreibung', type: 'textarea', span: 2 },
    { key: 'photo_url', label: 'Foto', type: 'image', bucket: 'schicht-images', folder: 'faults', span: 2 },
    { key: 'opened_at', label: 'Geöffnet', type: 'datetime' },
  ],
  search: ['title', 'machine_name', 'code', 'description'],
  filters: [
    { key: 'priority', label: 'Priorität', options: FAULT_PRIORITY },
    { key: 'status', label: 'Status', options: FAULT_STATUS },
  ],
  defaultSort: { key: 'opened_at', ascending: false },
  exportCsv: true,
};

export const RESOURCES: Resource[] = [
  timeStamps,
  machines,
  productionLines,
  shiftSlots,
  reports,
  messages,
  faults,
];
