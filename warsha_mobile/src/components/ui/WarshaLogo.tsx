import { Image } from 'expo-image';

const logo = require('../../../assets/brand/Warsha-logo.png');

/** Brand logo. Port of WarshaLogo (warsha_app/lib/core/widgets/warsha_logo_widget.dart). */
export function WarshaLogo({ size = 80 }: { size?: number }) {
  return (
    <Image
      source={logo}
      style={{ width: size, height: size }}
      contentFit="contain"
      accessibilityLabel="Warsha"
    />
  );
}
