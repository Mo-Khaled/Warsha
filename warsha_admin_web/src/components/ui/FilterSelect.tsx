import { ChevronDown } from 'lucide-react';
import { C } from './tokens';

interface FilterSelectProps {
  value: string;
  onChange: (v: string) => void;
  options: { label: string; value: string }[];
  placeholder: string;
  width?: number;
}

export function FilterSelect({
  value,
  onChange,
  options,
  placeholder,
  width = 160,
}: FilterSelectProps) {
  return (
    <div className="relative" style={{ width }}>
      <select
        value={value}
        onChange={(e) => onChange(e.target.value)}
        className="w-full appearance-none rounded-lg border bg-white pl-3 pr-8 outline-none"
        style={{
          height:      40,
          borderColor: C.border,
          color:       value ? C.text : C.textMuted,
          fontSize:    13,
          cursor:      'pointer',
        }}
      >
        <option value="">{placeholder}</option>
        {options.map((o) => (
          <option key={o.value} value={o.value}>
            {o.label}
          </option>
        ))}
      </select>
      <ChevronDown
        size={14}
        color={C.textMuted}
        strokeWidth={2}
        className="pointer-events-none absolute right-2.5 top-3.5"
      />
    </div>
  );
}
