import { C } from './tokens';

interface NameFieldProps {
  label:       string;
  value:       string;
  onChange:    (v: string) => void;
  placeholder: string;
}

export function NameField({ label, value, onChange, placeholder }: NameFieldProps) {
  return (
    <div className="flex flex-col gap-1.5">
      <label style={{ color: C.text, fontSize: 14, fontWeight: 600 }}>
        {label} <span style={{ color: C.error }}>*</span>
      </label>
      <input
        autoFocus
        value={value}
        onChange={(e) => onChange(e.target.value)}
        placeholder={placeholder}
        className="w-full rounded-lg border px-3 outline-none"
        style={{ height: 40, borderColor: C.border, fontSize: 14, color: C.text }}
      />
    </div>
  );
}
