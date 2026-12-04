/**
 * Port of warsha_app/lib/core/utils/photo_picker.dart. Asks for the source
 * (library or camera) and returns a file part ready for multipart upload, or
 * null if the user cancelled. The Flutter "Files" source is dropped: on iOS it
 * duplicated the photo library, and it needs a separate document picker.
 */
import { Alert } from 'react-native';
import * as ImagePicker from 'expo-image-picker';
import i18n from '@/i18n';

/** React Native's FormData accepts this shape where the web expects a Blob. */
export interface PickedFile {
  uri: string;
  name: string;
  type: string;
}

function askSource(title: string): Promise<'library' | 'camera' | null> {
  const t = i18n.t.bind(i18n);
  return new Promise((resolve) => {
    Alert.alert(
      title,
      undefined,
      [
        { text: t('photoSourcePhotos'), onPress: () => resolve('library') },
        { text: t('photoSourceCamera'), onPress: () => resolve('camera') },
        { text: t('cancel'), style: 'cancel', onPress: () => resolve(null) },
      ],
      { cancelable: true, onDismiss: () => resolve(null) },
    );
  });
}

export async function pickPhoto(title: string): Promise<PickedFile | null> {
  const source = await askSource(title);
  if (!source) return null;

  const options: ImagePicker.ImagePickerOptions = { mediaTypes: ['images'], quality: 0.8, allowsEditing: true };
  if (source === 'camera') {
    const perm = await ImagePicker.requestCameraPermissionsAsync();
    if (!perm.granted) throw new Error('CAMERA_PERMISSION_DENIED');
  }
  const result =
    source === 'camera' ? await ImagePicker.launchCameraAsync(options) : await ImagePicker.launchImageLibraryAsync(options);
  const asset = result.canceled ? null : result.assets[0];
  if (!asset) return null;
  return {
    uri: asset.uri,
    name: asset.fileName ?? `photo-${Date.now()}.jpg`,
    type: asset.mimeType ?? 'image/jpeg',
  };
}

/** Passes a picked file where the generated client expects a Blob. */
export const asBlob = (file: PickedFile) => file as unknown as Blob;
