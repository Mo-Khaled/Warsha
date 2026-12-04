/**
 * Avatars: initials on card-highlight (no gradients), workshop photo with a
 * monogram fallback, and vehicle brand logos.
 */
import { useState } from 'react';
import { View } from 'react-native';
import { Image } from 'expo-image';
import { useTheme } from '@/theme/ThemeProvider';
import { Text } from './Text';

function firstChar(s: string): string {
  return Array.from(s.trim())[0]?.toUpperCase() ?? '';
}

export function MonogramAvatar({
  name,
  size = 40,
  radius = 12,
  background,
  foreground,
}: {
  name: string;
  size?: number;
  radius?: number;
  background?: string;
  foreground?: string;
}) {
  const { colors } = useTheme();
  return (
    <View
      style={{
        width: size,
        height: size,
        borderRadius: radius,
        backgroundColor: background ?? colors.cardHighlight,
        alignItems: 'center',
        justifyContent: 'center',
      }}
    >
      <Text weight={700} style={{ color: foreground ?? colors.textPrimary, fontSize: size * 0.38 }}>
        {firstChar(name) || '?'}
      </Text>
    </View>
  );
}

/** Image with a fallback element while loading or on error. */
function FallbackImage({
  uri,
  size,
  radius,
  fallback,
  contentFit = 'cover',
}: {
  uri: string | null | undefined;
  size: number;
  radius: number;
  fallback: React.ReactNode;
  contentFit?: 'cover' | 'contain';
}) {
  const [failed, setFailed] = useState(false);
  if (!uri || failed) return <>{fallback}</>;
  return (
    <View style={{ width: size, height: size, borderRadius: radius, overflow: 'hidden' }}>
      <View style={{ position: 'absolute', inset: 0 }}>{fallback}</View>
      <Image
        source={{ uri }}
        style={{ width: size, height: size }}
        contentFit={contentFit}
        cachePolicy="memory-disk"
        transition={0}
        onError={() => setFailed(true)}
      />
    </View>
  );
}

function initials(name: string): string {
  const parts = name.trim().split(/\s+/).filter(Boolean);
  if (parts.length === 0) return 'W';
  if (parts.length === 1) return firstChar(parts[0]!);
  return (firstChar(parts[0]!) + firstChar(parts[parts.length - 1]!)).toUpperCase();
}

export function UserAvatar({ photoUrl, name, size = 46 }: { photoUrl?: string | null; name: string; size?: number }) {
  const { colors } = useTheme();
  const fallback = (
    <View style={{ width: size, height: size, borderRadius: size / 2, backgroundColor: colors.cardHighlight, alignItems: 'center', justifyContent: 'center' }}>
      <Text weight={700} style={{ color: colors.textPrimary, fontSize: size * 0.36 }}>
        {initials(name)}
      </Text>
    </View>
  );
  return (
    <View accessible accessibilityLabel={name} style={{ width: size, height: size, borderRadius: size / 2, overflow: 'hidden' }}>
      <FallbackImage uri={photoUrl} size={size} radius={size / 2} fallback={fallback} />
    </View>
  );
}

export function WorkshopAvatar({
  name,
  photos,
  size = 40,
  radius = 10,
}: {
  name: string;
  photos?: string[] | null;
  size?: number;
  radius?: number;
}) {
  return (
    <FallbackImage
      uri={photos?.[0]}
      size={size}
      radius={radius}
      fallback={<MonogramAvatar name={name} size={size} radius={radius} />}
    />
  );
}

/** Vehicle brand logo (admin-uploaded), or a monogram when there is none. */
export function BrandLogo({
  brandName,
  logoUrl,
  size = 40,
  radius = 10,
}: {
  brandName: string;
  logoUrl?: string | null;
  size?: number;
  radius?: number;
}) {
  const { colors } = useTheme();
  const fallback = <MonogramAvatar name={brandName} size={size} radius={radius} />;
  if (!logoUrl) return fallback;
  return (
    <View style={{ width: size, height: size, borderRadius: radius, backgroundColor: colors.cardHighlight }}>
      <FallbackImage uri={logoUrl} size={size} radius={radius} fallback={fallback} contentFit="contain" />
    </View>
  );
}
