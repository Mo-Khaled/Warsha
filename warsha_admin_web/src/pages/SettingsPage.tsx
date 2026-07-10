import { useState, useEffect, useCallback } from 'react';
import {
  Settings, Shield, Bell, Store, CalendarDays,
  Save, RotateCcw, CheckCircle2, AlertTriangle,
  Upload, ChevronDown, Info, Phone, Mail, Globe,
} from 'lucide-react';
import type { LucideIcon } from 'lucide-react';
import { AdminTopbar }  from '@/components/layout/AdminTopbar';
import { WarshaLogo }   from '@/components/layout/WarshaLogo';
import { ToastStack }   from '@/components/ui/ToastStack';
import { useToast }     from '@/hooks/useToast';
import { getPlatformConfig, updatePlatformConfig } from '@/api/config';
import { C }            from '@/components/ui/tokens';

// ─── Types ────────────────────────────────────────────────────────────────────

type SectionKey = 'general' | 'security' | 'notifications' | 'policies' | 'booking';

// ─── Default settings data ────────────────────────────────────────────────────

const DEFAULTS = {
  general: {
    appName:            'Warsha',
    supportEmail:       'support@warsha.app',
    supportPhone:       '+966 11 000 0000',
    website:            'https://warsha.app',
    logoUploaded:       true,
    platformActive:     true,
    maintenanceMessage: '',
    allowRegistrations: true,
    workshopOnboarding: true,
  },
  security: {
    minPassLength:      8,
    requireUppercase:   true,
    requireNumber:      true,
    requireSpecial:     false,
    sessionTimeout:     '4h',
    adminSessionTimeout:'1h',
    multiSession:       true,
    require2faAdmin:    false,
    require2faOwner:    false,
    allow2faApp:        true,
    allow2faSms:        true,
    allow2faEmail:      true,
  },
  notifications: {
    emailNewUser:          true,
    emailNewWorkshop:      true,
    emailBookingCreated:   true,
    emailBookingConfirmed: true,
    emailJobCompleted:     true,
    emailReviewPosted:     false,
    emailPaymentReceived:  true,
    pushEnabled:           true,
    pushNewBooking:        true,
    pushJobStatus:         true,
    pushNewReview:         false,
    dailyDigest:           'disabled' as string,
  },
  policies: {
    approvalMode:      'review' as 'review' | 'auto' | 'auto_verified',
    updateMode:        'review' as 'review' | 'immediate',
    hoursMode:         'immediate' as 'immediate' | 'review',
    autoSuspend:       true,
    suspendThreshold:  3,
    suspendWindow:     '7d' as string,
  },
  booking: {
    minAdvanceHours:    4,
    maxAdvanceDays:     30,
    sameDayEnabled:     true,
    sameDayCutoff:      '18:00',
    cancellationHours:  2,
    afterCancelPolicy:  'notify' as 'block' | 'notify',
    maxConcurrent:      10,
    waitlistEnabled:    false,
  },
};

type SettingsData = typeof DEFAULTS;

// ─── Helpers ──────────────────────────────────────────────────────────────────

function deepEqual(a: unknown, b: unknown): boolean {
  return JSON.stringify(a) === JSON.stringify(b);
}

function cloneSection<K extends SectionKey>(s: SettingsData[K]): SettingsData[K] {
  return JSON.parse(JSON.stringify(s)) as SettingsData[K];
}

// ─── Settings-specific form primitives ────────────────────────────────────────
// These are only used by SettingsPage and intentionally kept private here.

function SubHeading({ children }: { children: string }) {
  return (
    <div
      className="mb-1 mt-4"
      style={{ color: C.textMuted, fontSize: 11, fontWeight: 600, textTransform: 'uppercase', letterSpacing: '0.06em' }}
    >
      {children}
    </div>
  );
}

function FormRow({ label, hint, error, children }: {
  label:    string;
  hint?:    string;
  error?:   string;
  children: React.ReactNode;
}) {
  return (
    <div
      className="grid items-start gap-4 py-4"
      style={{ gridTemplateColumns: '220px 1fr', borderBottom: `1px solid ${C.borderLight}` }}
    >
      <div>
        <p style={{ color: C.text, fontSize: 14, fontWeight: 600 }}>{label}</p>
        {hint && <p style={{ color: C.textMuted, fontSize: 12, marginTop: 2, lineHeight: 1.45 }}>{hint}</p>}
      </div>
      <div>
        {children}
        {error && <p className="mt-1" style={{ color: C.error, fontSize: 12 }}>{error}</p>}
      </div>
    </div>
  );
}

function STextInput({ value, onChange, placeholder, disabled, error, type = 'text', width }: {
  value:        string;
  onChange:     (v: string) => void;
  placeholder?: string;
  disabled?:    boolean;
  error?:       boolean;
  type?:        string;
  width?:       number;
}) {
  return (
    <input
      type={type}
      value={value}
      onChange={(e) => onChange(e.target.value)}
      placeholder={placeholder}
      disabled={disabled}
      className="rounded-lg border bg-white px-3 outline-none"
      style={{
        height:          40,
        fontSize:        14,
        color:           C.text,
        borderColor:     error ? C.error : C.border,
        backgroundColor: disabled ? '#F9FAFB' : '#FFFFFF',
        width:           width ?? '100%',
        maxWidth:        width ? width : 480,
        cursor:          disabled ? 'not-allowed' : 'text',
      }}
    />
  );
}

function Toggle({ value, onChange }: { value: boolean; onChange: (v: boolean) => void }) {
  return (
    <button
      onClick={() => onChange(!value)}
      className="relative inline-flex h-6 w-11 items-center rounded-full transition-colors"
      style={{ backgroundColor: value ? C.accent : '#CBD5E1' }}
      role="switch"
      aria-checked={value}
    >
      <span className={`absolute h-5 w-5 rounded-full bg-white shadow transition-transform ${value ? 'right-0.5' : 'left-0.5'}`} />
    </button>
  );
}

function SSelect({ value, onChange, options, width = 220 }: {
  value:    string;
  onChange: (v: string) => void;
  options:  { label: string; value: string }[];
  width?:   number;
}) {
  return (
    <div className="relative" style={{ width }}>
      <select
        value={value}
        onChange={(e) => onChange(e.target.value)}
        className="w-full appearance-none rounded-lg border bg-white pl-3 pr-8 outline-none"
        style={{ height: 40, fontSize: 14, color: C.text, borderColor: C.border, cursor: 'pointer' }}
      >
        {options.map((o) => <option key={o.value} value={o.value}>{o.label}</option>)}
      </select>
      <ChevronDown size={14} color={C.textMuted} strokeWidth={2} className="pointer-events-none absolute right-2.5 top-3.5" />
    </div>
  );
}

function NumberStepper({ value, onChange, min = 0, max = 999 }: {
  value:    number;
  onChange: (v: number) => void;
  min?:     number;
  max?:     number;
}) {
  return (
    <div className="flex items-center rounded-lg border bg-white" style={{ borderColor: C.border, width: 120, height: 40 }}>
      <button
        onClick={() => onChange(Math.max(min, value - 1))}
        className="flex h-full w-10 items-center justify-center"
        style={{ color: C.textSecond, fontSize: 18 }}
      >
        −
      </button>
      <span className="flex-1 text-center" style={{ color: C.text, fontSize: 14, fontWeight: 600 }}>{value}</span>
      <button
        onClick={() => onChange(Math.min(max, value + 1))}
        className="flex h-full w-10 items-center justify-center"
        style={{ color: C.textSecond, fontSize: 18 }}
      >
        +
      </button>
    </div>
  );
}

function RadioGroup({ value, onChange, options }: {
  value:    string;
  onChange: (v: string) => void;
  options:  { label: string; desc?: string; value: string }[];
}) {
  return (
    <div className="flex flex-col gap-2.5">
      {options.map((o) => (
        <label key={o.value} className="flex cursor-pointer items-start gap-3">
          <span
            onClick={() => onChange(o.value)}
            className="mt-0.5 flex h-4 w-4 shrink-0 items-center justify-center rounded-full border-2 transition-colors"
            style={{
              borderColor:     value === o.value ? C.accent : '#D1D5DB',
              backgroundColor: value === o.value ? C.accent : '#FFFFFF',
            }}
          >
            {value === o.value && <span className="h-1.5 w-1.5 rounded-full bg-white" />}
          </span>
          <div onClick={() => onChange(o.value)}>
            <p style={{ color: C.text, fontSize: 14, fontWeight: 500, lineHeight: 1.2 }}>{o.label}</p>
            {o.desc && <p style={{ color: C.textMuted, fontSize: 12, marginTop: 2 }}>{o.desc}</p>}
          </div>
        </label>
      ))}
    </div>
  );
}

function CheckboxRow({ checked, onChange, label, hint }: {
  checked:  boolean;
  onChange: (v: boolean) => void;
  label:    string;
  hint?:    string;
}) {
  return (
    <label className="flex cursor-pointer items-start gap-3 py-2">
      <span
        onClick={() => onChange(!checked)}
        className="mt-0.5 flex h-4 w-4 shrink-0 items-center justify-center rounded"
        style={{ border: `2px solid ${checked ? C.accent : '#D1D5DB'}`, backgroundColor: checked ? C.accent : '#FFFFFF' }}
      >
        {checked && <CheckCircle2 size={11} color="#FFFFFF" strokeWidth={3} />}
      </span>
      <div onClick={() => onChange(!checked)}>
        <p style={{ color: C.text, fontSize: 14 }}>{label}</p>
        {hint && <p style={{ color: C.textMuted, fontSize: 12 }}>{hint}</p>}
      </div>
    </label>
  );
}

function SectionWrapper({ title, desc, dirty, saving, onSave, onReset, children }: {
  title:    string;
  desc:     string;
  dirty:    boolean;
  saving:   boolean;
  onSave:   () => void;
  onReset:  () => void;
  children: React.ReactNode;
}) {
  return (
    <div className="rounded-xl bg-white" style={{ boxShadow: C.shadow }}>
      {/* Header */}
      <div className="flex items-start justify-between border-b px-6 py-5" style={{ borderColor: C.border }}>
        <div>
          <div className="flex items-center gap-2">
            <h2 style={{ color: C.text, fontSize: 18, fontWeight: 600 }}>{title}</h2>
            {dirty && (
              <span
                className="flex items-center gap-1 rounded-full px-2 py-0.5"
                style={{ backgroundColor: '#FFFBEB', border: '1px solid #FDE68A' }}
              >
                <span className="h-1.5 w-1.5 rounded-full" style={{ backgroundColor: C.warning }} />
                <span style={{ color: '#D97706', fontSize: 11, fontWeight: 600 }}>Unsaved changes</span>
              </span>
            )}
          </div>
          <p className="mt-1" style={{ color: C.textSecond, fontSize: 14 }}>{desc}</p>
        </div>
      </div>
      {/* Content */}
      <div className="px-6">{children}</div>
      {/* Footer */}
      <div className="flex items-center justify-between border-t px-6 py-4" style={{ borderColor: C.border }}>
        <button
          onClick={onReset}
          disabled={!dirty}
          className="flex items-center gap-2 rounded-lg border px-4 py-2"
          style={{ borderColor: C.border, color: dirty ? C.textSecond : C.textDisabled, fontSize: 14, fontWeight: 600, height: 40, cursor: dirty ? 'pointer' : 'not-allowed' }}
        >
          <RotateCcw size={15} strokeWidth={2} /> Reset
        </button>
        <button
          onClick={onSave}
          disabled={!dirty || saving}
          className="flex items-center gap-2 rounded-lg px-5 py-2"
          style={{ backgroundColor: dirty ? C.accent : '#93B4FB', color: '#FFFFFF', fontSize: 14, fontWeight: 600, height: 40, cursor: dirty ? 'pointer' : 'not-allowed' }}
        >
          {saving
            ? <><div className="h-4 w-4 animate-spin rounded-full border-2 border-white border-t-transparent" /> Saving…</>
            : <><Save size={15} strokeWidth={2} /> Save Changes</>
          }
        </button>
      </div>
    </div>
  );
}

// ─── Settings-specific dialogs ────────────────────────────────────────────────

function ConfirmSaveDialog({ section, onConfirm, onClose }: { section: string; onConfirm: () => void; onClose: () => void }) {
  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center" style={{ backgroundColor: 'rgba(0,0,0,0.5)' }} onClick={onClose}>
      <div className="w-full max-w-[420px] rounded-2xl bg-white p-6" style={{ boxShadow: C.shadowLg }} onClick={(e) => e.stopPropagation()}>
        <div className="mx-auto mb-4 flex h-14 w-14 items-center justify-center rounded-full" style={{ backgroundColor: C.accentBg }}>
          <Save size={26} color={C.accent} strokeWidth={2} />
        </div>
        <h3 className="text-center" style={{ color: C.text, fontSize: 20, fontWeight: 700 }}>Save {section} Settings?</h3>
        <p className="mt-2 text-center" style={{ color: C.textSecond, fontSize: 14, lineHeight: 1.6 }}>
          These changes will apply platform-wide immediately. Make sure all values are correct before saving.
        </p>
        <div className="mt-5 flex flex-col gap-2">
          <button onClick={onConfirm} className="flex h-10 w-full items-center justify-center gap-2 rounded-lg" style={{ backgroundColor: C.accent, color: '#FFFFFF', fontSize: 14, fontWeight: 600 }}>
            <Save size={15} strokeWidth={2} /> Confirm &amp; Save
          </button>
          <button onClick={onClose} className="h-9 w-full text-center" style={{ color: C.textSecond, fontSize: 14, fontWeight: 500 }}>Cancel</button>
        </div>
      </div>
    </div>
  );
}

function UnsavedChangesDialog({ section, onDiscard, onClose }: { section: string; onDiscard: () => void; onClose: () => void }) {
  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center" style={{ backgroundColor: 'rgba(0,0,0,0.5)' }} onClick={onClose}>
      <div className="w-full max-w-[420px] rounded-2xl bg-white p-6" style={{ boxShadow: C.shadowLg }} onClick={(e) => e.stopPropagation()}>
        <div className="mx-auto mb-4 flex h-14 w-14 items-center justify-center rounded-full" style={{ backgroundColor: C.warningBg }}>
          <AlertTriangle size={26} color={C.warning} strokeWidth={2} />
        </div>
        <h3 className="text-center" style={{ color: C.text, fontSize: 20, fontWeight: 700 }}>Unsaved Changes</h3>
        <p className="mt-2 text-center" style={{ color: C.textSecond, fontSize: 14, lineHeight: 1.6 }}>
          You have unsaved changes in <strong>{section}</strong> settings. Do you want to discard them and continue?
        </p>
        <div className="mt-5 flex flex-col gap-2">
          <button onClick={onClose} className="flex h-10 w-full items-center justify-center gap-2 rounded-lg" style={{ backgroundColor: C.accent, color: '#FFFFFF', fontSize: 14, fontWeight: 600 }}>
            Stay &amp; Review Changes
          </button>
          <button onClick={onDiscard} className="h-9 w-full text-center" style={{ color: C.error, fontSize: 14, fontWeight: 500 }}>Discard &amp; Leave</button>
        </div>
      </div>
    </div>
  );
}

// ─── Section: General ─────────────────────────────────────────────────────────

function GeneralSection({ data, onChange }: { data: SettingsData['general']; onChange: (d: SettingsData['general']) => void }) {
  const s = <K extends keyof SettingsData['general']>(k: K, v: SettingsData['general'][K]) => onChange({ ...data, [k]: v });
  const emailValid = !data.supportEmail || /^[^@]+@[^@]+\.[^@]+$/.test(data.supportEmail);
  const nameError  = !data.appName.trim() ? 'Application name is required' : '';

  return (
    <>
      <SubHeading>Application Identity</SubHeading>

      <FormRow label="Application Name" hint="Shown in emails, notifications, and browser tabs." error={nameError}>
        <STextInput value={data.appName} onChange={(v) => s('appName', v)} placeholder="Warsha" error={!!nameError} width={320} />
      </FormRow>

      <FormRow label="Logo" hint="Upload a PNG or SVG. Recommended size: 200×60px.">
        <div className="flex items-center gap-4">
          {data.logoUploaded ? (
            <div className="flex h-16 w-32 items-center justify-center rounded-xl border" style={{ borderColor: C.border, backgroundColor: '#F9FAFB' }}>
              <WarshaLogo size={40} />
            </div>
          ) : (
            <div className="flex h-16 w-32 items-center justify-center rounded-xl border-2 border-dashed" style={{ borderColor: C.border }}>
              <Upload size={20} color={C.textDisabled} strokeWidth={2} />
            </div>
          )}
          <div className="flex flex-col gap-2">
            <button
              onClick={() => s('logoUploaded', true)}
              className="flex items-center gap-2 rounded-lg border px-3 py-1.5"
              style={{ borderColor: C.border, color: C.text, fontSize: 13, fontWeight: 600, height: 36 }}
            >
              <Upload size={14} strokeWidth={2} /> Upload Logo
            </button>
            {data.logoUploaded && (
              <button onClick={() => s('logoUploaded', false)} style={{ color: C.error, fontSize: 12, fontWeight: 500 }}>Remove</button>
            )}
          </div>
        </div>
      </FormRow>

      <SubHeading>Contact Information</SubHeading>

      <FormRow label="Support Email" hint="Used for platform notifications and user replies." error={!emailValid ? 'Enter a valid email address' : ''}>
        <div className="flex items-center gap-2" style={{ maxWidth: 380 }}>
          <Mail size={16} color={C.textMuted} strokeWidth={2} />
          <STextInput value={data.supportEmail} onChange={(v) => s('supportEmail', v)} placeholder="support@warsha.app" type="email" error={!emailValid} />
        </div>
      </FormRow>

      <FormRow label="Support Phone" hint="Shown on receipts and contact pages.">
        <div className="flex items-center gap-2" style={{ maxWidth: 260 }}>
          <Phone size={16} color={C.textMuted} strokeWidth={2} />
          <STextInput value={data.supportPhone} onChange={(v) => s('supportPhone', v)} placeholder="+966 11 000 0000" width={220} />
        </div>
      </FormRow>

      <FormRow label="Website URL">
        <div className="flex items-center gap-2" style={{ maxWidth: 360 }}>
          <Globe size={16} color={C.textMuted} strokeWidth={2} />
          <STextInput value={data.website} onChange={(v) => s('website', v)} placeholder="https://warsha.app" width={300} />
        </div>
      </FormRow>

      <SubHeading>Platform Status</SubHeading>

      <FormRow label="Platform Active" hint="Turn off to show a maintenance page to all users.">
        <Toggle value={data.platformActive} onChange={(v) => s('platformActive', v)} />
        {!data.platformActive && (
          <div className="mt-2 flex items-start gap-2 rounded-lg px-3 py-2" style={{ backgroundColor: C.errorBg, border: '1px solid #FECACA' }}>
            <AlertTriangle size={14} color={C.error} strokeWidth={2} className="mt-0.5 shrink-0" />
            <span style={{ color: C.error, fontSize: 12 }}>Platform is offline. All users will see the maintenance page.</span>
          </div>
        )}
      </FormRow>

      {!data.platformActive && (
        <FormRow label="Maintenance Message" hint="Shown to users on the maintenance screen.">
          <textarea
            value={data.maintenanceMessage}
            onChange={(e) => s('maintenanceMessage', e.target.value)}
            rows={3}
            placeholder="We're performing scheduled maintenance. Please check back soon."
            className="w-full max-w-md rounded-lg border px-3 py-2 outline-none"
            style={{ borderColor: C.border, color: C.text, fontSize: 13 }}
          />
        </FormRow>
      )}

      <FormRow label="Allow New Registrations" hint="Disable to stop new customer sign-ups.">
        <Toggle value={data.allowRegistrations} onChange={(v) => s('allowRegistrations', v)} />
      </FormRow>

      <FormRow label="Workshop Onboarding" hint="Allow new workshop owners to apply.">
        <Toggle value={data.workshopOnboarding} onChange={(v) => s('workshopOnboarding', v)} />
      </FormRow>

      <div className="h-5" />
    </>
  );
}

// ─── Section: Security ────────────────────────────────────────────────────────

function SecuritySection({ data, onChange }: { data: SettingsData['security']; onChange: (d: SettingsData['security']) => void }) {
  const s = <K extends keyof SettingsData['security']>(k: K, v: SettingsData['security'][K]) => onChange({ ...data, [k]: v });
  const [showPwStrength, setShowPwStrength] = useState(false);

  const passStrengthScore = [data.requireUppercase, data.requireNumber, data.requireSpecial, data.minPassLength >= 12].filter(Boolean).length;
  const strengthLabel = ['Weak', 'Fair', 'Good', 'Strong'][passStrengthScore] ?? 'Weak';
  const strengthColor = ['#EF4444', '#F59E0B', '#22C55E', '#22C55E'][passStrengthScore] ?? '#EF4444';

  const sessionOpts = [
    { label: '30 minutes', value: '30m'   },
    { label: '1 hour',     value: '1h'    },
    { label: '4 hours',    value: '4h'    },
    { label: '8 hours',    value: '8h'    },
    { label: 'Never',      value: 'never' },
  ];

  return (
    <>
      <SubHeading>Password Policy</SubHeading>

      <FormRow label="Minimum Length" hint="Users will be required to use at least this many characters.">
        <div className="flex items-center gap-4">
          <NumberStepper value={data.minPassLength} onChange={(v) => s('minPassLength', v)} min={6} max={32} />
          <button
            onMouseEnter={() => setShowPwStrength(true)}
            onMouseLeave={() => setShowPwStrength(false)}
            className="relative flex items-center gap-1.5 rounded-lg px-2.5 py-1"
            style={{ backgroundColor: C.borderLight, fontSize: 12, fontWeight: 600, color: strengthColor }}
          >
            <span className="h-2 w-2 rounded-full" style={{ backgroundColor: strengthColor }} />
            {strengthLabel} policy
            {showPwStrength && (
              <div className="absolute bottom-8 left-0 z-20 w-52 rounded-xl bg-white p-3" style={{ boxShadow: C.shadowMd, border: `1px solid ${C.border}` }}>
                <p style={{ color: C.text, fontSize: 12, fontWeight: 700, marginBottom: 6 }}>Policy strength</p>
                {[
                  { label: '8+ characters',    on: data.minPassLength >= 8  },
                  { label: '12+ characters',   on: data.minPassLength >= 12 },
                  { label: 'Uppercase letter',  on: data.requireUppercase   },
                  { label: 'Number required',   on: data.requireNumber      },
                  { label: 'Special character', on: data.requireSpecial     },
                ].map((r) => (
                  <div key={r.label} className="flex items-center gap-2 py-0.5">
                    <CheckCircle2 size={13} color={r.on ? C.success : '#D1D5DB'} strokeWidth={2} />
                    <span style={{ color: r.on ? C.text : C.textMuted, fontSize: 12 }}>{r.label}</span>
                  </div>
                ))}
              </div>
            )}
          </button>
        </div>
      </FormRow>

      <FormRow label="Complexity Requirements" hint="Enforce character type requirements for all users.">
        <div className="flex flex-col gap-1">
          <CheckboxRow checked={data.requireUppercase} onChange={(v) => s('requireUppercase', v)} label="Require at least one uppercase letter (A–Z)" />
          <CheckboxRow checked={data.requireNumber}    onChange={(v) => s('requireNumber',    v)} label="Require at least one number (0–9)" />
          <CheckboxRow checked={data.requireSpecial}   onChange={(v) => s('requireSpecial',   v)} label="Require at least one special character (!@#…)" />
        </div>
      </FormRow>

      <SubHeading>Session Management</SubHeading>

      <FormRow label="Session Timeout" hint="Automatically log users out after this period of inactivity.">
        <SSelect value={data.sessionTimeout} onChange={(v) => s('sessionTimeout', v)} options={sessionOpts} />
      </FormRow>

      <FormRow label="Admin Session Timeout" hint="Stricter timeout applied to administrator accounts.">
        <div className="flex items-center gap-3">
          <SSelect value={data.adminSessionTimeout} onChange={(v) => s('adminSessionTimeout', v)} options={sessionOpts} />
          <span className="flex items-center gap-1 rounded-full px-2.5 py-0.5" style={{ backgroundColor: C.warningBg, color: '#D97706', fontSize: 11, fontWeight: 600 }}>
            <AlertTriangle size={11} strokeWidth={2} /> Recommended: 1h
          </span>
        </div>
      </FormRow>

      <FormRow label="Allow Multiple Sessions" hint="Let users be logged in on multiple devices simultaneously.">
        <Toggle value={data.multiSession} onChange={(v) => s('multiSession', v)} />
      </FormRow>

      <SubHeading>Two-Factor Authentication</SubHeading>

      <FormRow label="Require 2FA for Admins" hint="Enforce 2FA on all administrator accounts.">
        <div className="flex items-center gap-3">
          <Toggle value={data.require2faAdmin} onChange={(v) => s('require2faAdmin', v)} />
          {!data.require2faAdmin && (
            <span className="flex items-center gap-1 rounded-full px-2.5 py-0.5" style={{ backgroundColor: C.warningBg, color: '#D97706', fontSize: 11, fontWeight: 600 }}>
              <AlertTriangle size={11} strokeWidth={2} /> Recommended
            </span>
          )}
        </div>
      </FormRow>

      <FormRow label="Require 2FA for Workshop Owners" hint="Enforce 2FA on all workshop owner accounts.">
        <Toggle value={data.require2faOwner} onChange={(v) => s('require2faOwner', v)} />
      </FormRow>

      <FormRow label="Allowed 2FA Methods" hint="Select which authentication methods users can enrol with.">
        <div className="flex flex-col gap-1">
          <CheckboxRow checked={data.allow2faApp}   onChange={(v) => s('allow2faApp',   v)} label="Authenticator App (TOTP)" hint="e.g. Google Authenticator, Authy" />
          <CheckboxRow checked={data.allow2faSms}   onChange={(v) => s('allow2faSms',   v)} label="SMS One-Time Password" />
          <CheckboxRow checked={data.allow2faEmail} onChange={(v) => s('allow2faEmail', v)} label="Email One-Time Password" />
        </div>
      </FormRow>

      <div className="h-5" />
    </>
  );
}

// ─── Section: Notifications ───────────────────────────────────────────────────

function NotificationsSection({ data, onChange }: { data: SettingsData['notifications']; onChange: (d: SettingsData['notifications']) => void }) {
  // eslint-disable-next-line @typescript-eslint/no-explicit-any
  const s = <K extends keyof SettingsData['notifications']>(k: K, v: SettingsData['notifications'][K]) => onChange({ ...data, [k]: v as any });

  type EmailRowKey = keyof Pick<SettingsData['notifications'],
    'emailNewUser' | 'emailNewWorkshop' | 'emailBookingCreated' | 'emailBookingConfirmed' |
    'emailJobCompleted' | 'emailReviewPosted' | 'emailPaymentReceived'
  >;

  const emailRows: { label: string; k: EmailRowKey; admin: boolean; owner: boolean; customer: boolean }[] = [
    { label: 'New User Registered',      k: 'emailNewUser',          admin: true,  owner: false, customer: false },
    { label: 'New Workshop Application', k: 'emailNewWorkshop',      admin: true,  owner: false, customer: false },
    { label: 'Booking Created',          k: 'emailBookingCreated',   admin: true,  owner: true,  customer: true  },
    { label: 'Booking Confirmed',        k: 'emailBookingConfirmed', admin: false, owner: true,  customer: true  },
    { label: 'Job Completed',            k: 'emailJobCompleted',     admin: false, owner: true,  customer: true  },
    { label: 'New Review Posted',        k: 'emailReviewPosted',     admin: true,  owner: true,  customer: false },
    { label: 'Payment Received',         k: 'emailPaymentReceived',  admin: true,  owner: true,  customer: false },
  ];

  const digestOpts = [
    { label: 'Disabled', value: 'disabled' },
    { label: '7:00 AM',  value: '07:00'    },
    { label: '8:00 AM',  value: '08:00'    },
    { label: '9:00 AM',  value: '09:00'    },
  ];

  return (
    <>
      <SubHeading>Email Notifications</SubHeading>

      <div className="py-3">
        <div className="overflow-hidden rounded-xl border" style={{ borderColor: C.border }}>
          <table className="w-full">
            <thead>
              <tr style={{ backgroundColor: '#F9FAFB' }}>
                <th scope="col" className="px-4 py-2.5 text-left" style={{ color: C.textSecond, fontSize: 12, fontWeight: 500, textTransform: 'uppercase', letterSpacing: '0.05em', width: '48%' }}>Event</th>
                {['Admin', 'Workshop Owner', 'Customer'].map((h) => (
                  <th scope="col" key={h} className="px-4 py-2.5 text-center" style={{ color: C.textSecond, fontSize: 12, fontWeight: 500, textTransform: 'uppercase', letterSpacing: '0.05em' }}>{h}</th>
                ))}
              </tr>
            </thead>
            <tbody>
              {emailRows.map((r, i) => (
                <tr key={r.k} style={{ backgroundColor: i % 2 === 0 ? '#FFFFFF' : '#FAFAFA', borderTop: `1px solid ${C.border}` }}>
                  <td className="px-4 py-3" style={{ color: C.text, fontSize: 14 }}>{r.label}</td>
                  {[r.admin, r.owner, r.customer].map((applies, ci) => (
                    <td key={ci} className="px-4 py-3 text-center">
                      {applies
                        ? <Toggle value={data[r.k]} onChange={(v) => s(r.k, v)} />
                        : <span style={{ color: C.border }}>—</span>}
                    </td>
                  ))}
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>

      <SubHeading>Push Notifications</SubHeading>

      <FormRow label="Enable Push Notifications" hint="Master switch. Disabling this turns off all push notifications.">
        <Toggle value={data.pushEnabled} onChange={(v) => s('pushEnabled', v)} />
      </FormRow>

      <div style={{ opacity: data.pushEnabled ? 1 : 0.4, pointerEvents: data.pushEnabled ? 'auto' : 'none' }}>
        <FormRow label="New Booking">
          <Toggle value={data.pushNewBooking} onChange={(v) => s('pushNewBooking', v)} />
        </FormRow>
        <FormRow label="Job Status Change">
          <Toggle value={data.pushJobStatus} onChange={(v) => s('pushJobStatus', v)} />
        </FormRow>
        <FormRow label="New Review Received">
          <Toggle value={data.pushNewReview} onChange={(v) => s('pushNewReview', v)} />
        </FormRow>
        <FormRow label="Daily Summary Digest" hint="Send a daily roll-up email at the specified time.">
          <SSelect value={data.dailyDigest} onChange={(v) => s('dailyDigest', v)} options={digestOpts} />
        </FormRow>
      </div>

      <div className="h-5" />
    </>
  );
}

// ─── Section: Workshop Policies ───────────────────────────────────────────────

function PoliciesSection({ data, onChange }: { data: SettingsData['policies']; onChange: (d: SettingsData['policies']) => void }) {
  // eslint-disable-next-line @typescript-eslint/no-explicit-any
  const s = <K extends keyof SettingsData['policies']>(k: K, v: SettingsData['policies'][K]) => onChange({ ...data, [k]: v as any });

  const windowOpts = [
    { label: '7 days',  value: '7d'  },
    { label: '14 days', value: '14d' },
    { label: '30 days', value: '30d' },
  ];

  return (
    <>
      <SubHeading>Approval Policy</SubHeading>

      <FormRow label="New Workshop Approval" hint="How new workshop applications are handled after submission.">
        <RadioGroup
          value={data.approvalMode}
          onChange={(v) => s('approvalMode', v as SettingsData['policies']['approvalMode'])}
          options={[
            { label: 'Require admin review before going live',                  value: 'review',       desc: 'Each new workshop must be manually reviewed and approved.' },
            { label: 'Auto-approve all new workshops',                          value: 'auto',         desc: 'Workshops go live immediately after signing up.' },
            { label: 'Auto-approve if phone verified & profile complete',       value: 'auto_verified', desc: 'Reduced risk with a lightweight automated check.' },
          ]}
        />
      </FormRow>

      <SubHeading>Profile Update Policy</SubHeading>

      <FormRow label="Workshop Profile Changes" hint="Controls how edits to workshop name, description, and address are handled.">
        <RadioGroup
          value={data.updateMode}
          onChange={(v) => s('updateMode', v as SettingsData['policies']['updateMode'])}
          options={[
            { label: 'Require admin review before changes go live', value: 'review',    desc: 'Changes are queued for approval before being published.' },
            { label: 'Apply changes immediately',                   value: 'immediate', desc: 'Changes go live without any admin review.' },
          ]}
        />
      </FormRow>

      <FormRow label="Working Hours Changes" hint="Workshop owners update their own schedules.">
        <RadioGroup
          value={data.hoursMode}
          onChange={(v) => s('hoursMode', v as SettingsData['policies']['hoursMode'])}
          options={[
            { label: 'Apply immediately (no review needed)', value: 'immediate' },
            { label: 'Require admin review',                 value: 'review'   },
          ]}
        />
      </FormRow>

      <SubHeading>Suspension Rules</SubHeading>

      <FormRow label="Auto-Suspend on Reports" hint="Automatically suspend a workshop when it reaches the report threshold.">
        <Toggle value={data.autoSuspend} onChange={(v) => s('autoSuspend', v)} />
      </FormRow>

      <div style={{ opacity: data.autoSuspend ? 1 : 0.4, pointerEvents: data.autoSuspend ? 'auto' : 'none' }}>
        <FormRow label="Report Threshold" hint="Number of unique user reports needed to trigger auto-suspension.">
          <div className="flex items-center gap-3">
            <NumberStepper value={data.suspendThreshold} onChange={(v) => s('suspendThreshold', v)} min={1} max={50} />
            <span style={{ color: C.textSecond, fontSize: 14 }}>reports</span>
          </div>
        </FormRow>
        <FormRow label="Within Time Window" hint="Reports are only counted within this rolling window.">
          <SSelect value={data.suspendWindow} onChange={(v) => s('suspendWindow', v)} options={windowOpts} />
        </FormRow>
      </div>

      <div className="h-5" />
    </>
  );
}

// ─── Section: Booking Rules ───────────────────────────────────────────────────

function BookingSection({ data, onChange }: { data: SettingsData['booking']; onChange: (d: SettingsData['booking']) => void }) {
  // eslint-disable-next-line @typescript-eslint/no-explicit-any
  const s = <K extends keyof SettingsData['booking']>(k: K, v: SettingsData['booking'][K]) => onChange({ ...data, [k]: v as any });

  const hourErr   = data.minAdvanceHours < 1  ? 'Must be at least 1 hour' : '';
  const dayErr    = data.maxAdvanceDays  < 1  ? 'Must be at least 1 day'  : '';
  const capErr    = data.maxConcurrent   < 1  ? 'Must be at least 1'      : '';
  const cancelErr = data.cancellationHours < 0 ? 'Cannot be negative'     : '';

  return (
    <>
      <SubHeading>Booking Window</SubHeading>

      <FormRow label="Minimum Advance Notice" hint="Customers cannot book a slot with less than this notice." error={hourErr}>
        <div className="flex items-center gap-3">
          <NumberStepper value={data.minAdvanceHours} onChange={(v) => s('minAdvanceHours', v)} min={0} max={72} />
          <span style={{ color: C.textSecond, fontSize: 14 }}>hours before appointment</span>
        </div>
      </FormRow>

      <FormRow label="Maximum Advance Booking" hint="How far ahead customers can schedule an appointment." error={dayErr}>
        <div className="flex items-center gap-3">
          <NumberStepper value={data.maxAdvanceDays} onChange={(v) => s('maxAdvanceDays', v)} min={1} max={365} />
          <span style={{ color: C.textSecond, fontSize: 14 }}>days</span>
        </div>
      </FormRow>

      <FormRow label="Allow Same-Day Bookings">
        <Toggle value={data.sameDayEnabled} onChange={(v) => s('sameDayEnabled', v)} />
      </FormRow>

      <div style={{ opacity: data.sameDayEnabled ? 1 : 0.4, pointerEvents: data.sameDayEnabled ? 'auto' : 'none' }}>
        <FormRow label="Same-Day Cutoff Time" hint="Customers cannot make same-day bookings after this time.">
          <input
            type="time"
            value={data.sameDayCutoff}
            onChange={(e) => s('sameDayCutoff', e.target.value)}
            className="rounded-lg border bg-white px-3 outline-none"
            style={{ height: 40, borderColor: C.border, fontSize: 14, color: C.text, width: 140 }}
          />
        </FormRow>
      </div>

      <SubHeading>Cancellation Rules</SubHeading>

      <FormRow label="Cancellation Window" hint="Customers can cancel up to this many hours before the appointment." error={cancelErr}>
        <div className="flex items-center gap-3">
          <NumberStepper value={data.cancellationHours} onChange={(v) => s('cancellationHours', v)} min={0} max={168} />
          <span style={{ color: C.textSecond, fontSize: 14 }}>hours before appointment</span>
        </div>
      </FormRow>

      <FormRow label="After-Window Policy" hint="What happens when a customer tries to cancel outside the allowed window.">
        <RadioGroup
          value={data.afterCancelPolicy}
          onChange={(v) => s('afterCancelPolicy', v as SettingsData['booking']['afterCancelPolicy'])}
          options={[
            { label: 'Block cancellation',                value: 'block',  desc: 'Customer cannot cancel — they must contact the workshop.' },
            { label: 'Allow with a notification penalty', value: 'notify', desc: 'Cancellation is permitted but the workshop is automatically notified.' },
          ]}
        />
      </FormRow>

      <SubHeading>Capacity Rules</SubHeading>

      <FormRow label="Max Concurrent Bookings" hint="Platform-wide default. Workshops can set their own lower limit." error={capErr}>
        <div className="flex items-center gap-3">
          <NumberStepper value={data.maxConcurrent} onChange={(v) => s('maxConcurrent', v)} min={1} max={100} />
          <span style={{ color: C.textSecond, fontSize: 14 }}>bookings per workshop at a time</span>
        </div>
      </FormRow>

      <FormRow label="Enable Waitlist" hint="Customers can join a waitlist when a workshop is at capacity.">
        <Toggle value={data.waitlistEnabled} onChange={(v) => s('waitlistEnabled', v)} />
        {data.waitlistEnabled && (
          <div className="mt-2 flex items-start gap-2 rounded-lg px-3 py-2" style={{ backgroundColor: C.accentBg, border: '1px solid #BFDBFE' }}>
            <Info size={14} color={C.accent} strokeWidth={2} className="mt-0.5 shrink-0" />
            <span style={{ color: '#1E40AF', fontSize: 12 }}>Customers on the waitlist are notified automatically when a slot opens up.</span>
          </div>
        )}
      </FormRow>

      <div className="h-5" />
    </>
  );
}

// ─── Nav config ───────────────────────────────────────────────────────────────

const SECTIONS: { key: SectionKey; label: string; icon: LucideIcon }[] = [
  { key: 'general',       label: 'General',           icon: Settings    },
  { key: 'security',      label: 'Security',          icon: Shield      },
  { key: 'notifications', label: 'Notifications',     icon: Bell        },
  { key: 'policies',      label: 'Workshop Policies', icon: Store       },
  { key: 'booking',       label: 'Booking Rules',     icon: CalendarDays },
];

const SECTION_DESC: Record<SectionKey, string> = {
  general:       'Application identity, contact details, and platform status.',
  security:      'Password complexity, session limits, and two-factor authentication.',
  notifications: 'Which events trigger email and push notifications, and for whom.',
  policies:      'How workshops are approved, updated, and suspended.',
  booking:       'Windows, cancellation rules, and capacity constraints.',
};

// ─── Main page ────────────────────────────────────────────────────────────────

export function SettingsPage() {
  const [active,       setActive]       = useState<SectionKey>('general');
  const [settings,     setSettings]     = useState<SettingsData>(DEFAULTS);
  const [saved,        setSaved]        = useState<SettingsData>(DEFAULTS);
  const [loading,      setLoading]      = useState(true);
  const [saving,       setSaving]       = useState(false);
  const [pendingNav,   setPendingNav]   = useState<SectionKey | null>(null);
  const [confirmSave,  setConfirmSave]  = useState(false);
  const [toasts, toast, dismiss]        = useToast();

  useEffect(() => {
    let cancelled = false;
    (async () => {
      try {
        const config = await getPlatformConfig();
        if (cancelled) return;
        const patch = { platformActive: config.isPlatformActive, maintenanceMessage: config.maintenanceMessage ?? '' };
        setSettings((prev) => ({ ...prev, general: { ...prev.general, ...patch } }));
        setSaved((prev) => ({ ...prev, general: { ...prev.general, ...patch } }));
      } catch {
        // Platform config is optional at load time — keep DEFAULTS on failure.
      } finally {
        if (!cancelled) setLoading(false);
      }
    })();
    return () => { cancelled = true; };
  }, []);

  const dirtyMap: Record<SectionKey, boolean> = {
    general:       !deepEqual(settings.general,       saved.general),
    security:      !deepEqual(settings.security,      saved.security),
    notifications: !deepEqual(settings.notifications, saved.notifications),
    policies:      !deepEqual(settings.policies,      saved.policies),
    booking:       !deepEqual(settings.booking,       saved.booking),
  };
  const isDirty = dirtyMap[active];

  function navigate(key: SectionKey) {
    if (isDirty && key !== active) { setPendingNav(key); return; }
    setActive(key);
  }

  const handleReset = useCallback(() => {
    setSettings((prev) => ({ ...prev, [active]: cloneSection(saved[active]) }));
  }, [active, saved]);

  async function handleConfirmSave() {
    setConfirmSave(false);
    setSaving(true);
    try {
      if (active === 'general') {
        await updatePlatformConfig({
          isPlatformActive: settings.general.platformActive,
          maintenanceMessage: settings.general.maintenanceMessage || null,
        });
      }
      setSaved((prev) => ({ ...prev, [active]: cloneSection(settings[active]) }));
      const label = SECTIONS.find((s) => s.key === active)?.label;
      toast('success', `${label} settings saved successfully.`);
    } catch {
      toast('error', 'Failed to save settings. Please try again.');
    } finally {
      setSaving(false);
    }
  }

  function handleDiscard() {
    setSettings((prev) => ({ ...prev, [active]: cloneSection(saved[active]) }));
    if (pendingNav) setActive(pendingNav);
    setPendingNav(null);
  }

  function update<K extends SectionKey>(k: K, v: SettingsData[K]) {
    setSettings((prev) => ({ ...prev, [k]: v }));
  }

  const totalDirty = Object.values(dirtyMap).filter(Boolean).length;
  const activeSec  = SECTIONS.find((s) => s.key === active)!;

  // ── Loading skeleton ──────────────────────────────────────────────────────

  if (loading) {
    return (
      <div className="flex h-full flex-col">
        <AdminTopbar title="Settings" />
        <div className="flex-1 p-8">
          <div className="flex gap-6">
            <div className="flex w-52 shrink-0 flex-col gap-1 rounded-xl bg-white p-3" style={{ boxShadow: C.shadow }}>
              {SECTIONS.map((_, i) => (
                <div key={i} className="h-10 animate-pulse rounded-lg" style={{ backgroundColor: '#E5E7EB' }} />
              ))}
            </div>
            <div className="flex-1 rounded-xl bg-white p-6" style={{ boxShadow: C.shadow }}>
              <div className="h-5 w-48 animate-pulse rounded" style={{ backgroundColor: '#E5E7EB' }} />
              <div className="mt-2 h-3 w-72 animate-pulse rounded" style={{ backgroundColor: '#F3F4F6' }} />
              <div className="mt-8 flex flex-col gap-6">
                {Array.from({ length: 5 }).map((_, i) => (
                  <div key={i} className="grid gap-4 border-b pb-5" style={{ gridTemplateColumns: '220px 1fr', borderColor: '#F3F4F6' }}>
                    <div>
                      <div className="h-3.5 w-32 animate-pulse rounded" style={{ backgroundColor: '#E5E7EB' }} />
                      <div className="mt-1.5 h-2.5 w-44 animate-pulse rounded" style={{ backgroundColor: '#F3F4F6' }} />
                    </div>
                    <div className="h-10 w-64 animate-pulse rounded-lg" style={{ backgroundColor: '#E5E7EB' }} />
                  </div>
                ))}
              </div>
            </div>
          </div>
        </div>
      </div>
    );
  }

  // ─────────────────────────────────────────────────────────────────────────

  return (
    <div className="flex h-full flex-col">
      <AdminTopbar
        title="Settings"
        action={
          totalDirty > 0 ? (
            <span className="flex items-center gap-1.5 rounded-full px-2.5 py-1" style={{ backgroundColor: '#FFFBEB', border: '1px solid #FDE68A' }}>
              <span className="h-2 w-2 rounded-full" style={{ backgroundColor: C.warning }} />
              <span style={{ color: '#D97706', fontSize: 12, fontWeight: 600 }}>
                Unsaved changes in {totalDirty} section{totalDirty > 1 ? 's' : ''}
              </span>
            </span>
          ) : undefined
        }
      />

      <div className="flex-1 overflow-y-auto p-8">
        <div className="flex items-start gap-6">

          {/* Left nav — sticky */}
          <div
            className="w-52 shrink-0 overflow-hidden rounded-xl bg-white"
            style={{ boxShadow: C.shadow, position: 'sticky', top: 0 }}
          >
            <div className="border-b px-4 py-3" style={{ borderColor: C.border }}>
              <p style={{ color: C.textMuted, fontSize: 11, fontWeight: 600, textTransform: 'uppercase', letterSpacing: '0.06em' }}>Settings</p>
            </div>
            <nav className="p-2">
              {SECTIONS.map((sec) => {
                const SIcon    = sec.icon;
                const isActive = sec.key === active;
                const hasDirty = dirtyMap[sec.key];
                return (
                  <button
                    key={sec.key}
                    onClick={() => navigate(sec.key)}
                    className="relative flex w-full items-center gap-3 rounded-lg px-3 py-2.5 text-left transition-colors"
                    style={{ backgroundColor: isActive ? C.accentBg : 'transparent' }}
                  >
                    {isActive && (
                      <span
                        className="absolute left-0 top-1/2 h-5 w-[3px] -translate-y-1/2 rounded-full"
                        style={{ backgroundColor: C.accent }}
                      />
                    )}
                    <SIcon size={17} color={isActive ? C.accent : C.textMuted} strokeWidth={2} />
                    <span className="flex-1" style={{ color: isActive ? C.accent : C.textSecond, fontSize: 14, fontWeight: isActive ? 600 : 500 }}>
                      {sec.label}
                    </span>
                    {hasDirty && <span className="h-2 w-2 rounded-full" style={{ backgroundColor: C.warning }} />}
                  </button>
                );
              })}
            </nav>
          </div>

          {/* Section content */}
          <div className="min-w-0 flex-1">
            <SectionWrapper
              title={activeSec.label}
              desc={SECTION_DESC[active]}
              dirty={isDirty}
              saving={saving}
              onSave={() => setConfirmSave(true)}
              onReset={handleReset}
            >
              {active === 'general'       && <GeneralSection       data={settings.general}       onChange={(d) => update('general', d)} />}
              {active === 'security'      && <SecuritySection      data={settings.security}      onChange={(d) => update('security', d)} />}
              {active === 'notifications' && <NotificationsSection data={settings.notifications} onChange={(d) => update('notifications', d)} />}
              {active === 'policies'      && <PoliciesSection      data={settings.policies}      onChange={(d) => update('policies', d)} />}
              {active === 'booking'       && <BookingSection       data={settings.booking}       onChange={(d) => update('booking', d)} />}
            </SectionWrapper>
          </div>
        </div>
      </div>

      {/* Dialogs */}
      {confirmSave && (
        <ConfirmSaveDialog
          section={activeSec.label}
          onConfirm={() => void handleConfirmSave()}
          onClose={() => setConfirmSave(false)}
        />
      )}
      {pendingNav && (
        <UnsavedChangesDialog
          section={activeSec.label}
          onDiscard={handleDiscard}
          onClose={() => setPendingNav(null)}
        />
      )}

      <ToastStack toasts={toasts} dismiss={dismiss} />
    </div>
  );
}
