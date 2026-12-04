/**
 * TEMPORARY component gallery for the redesign (step 2). Dev builds only:
 * open warsha://dev/gallery. Renders every shared component with theme and
 * direction toggles. Strings are hardcoded samples on purpose; delete this
 * route once the screens are restyled.
 */
import { useState } from 'react';
import { LogBox, ScrollView, View } from 'react-native';
import { Redirect } from 'expo-router';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { useTheme } from '@/theme/ThemeProvider';
import { categoryColors } from '@/theme/tokens';
import {
  AppButton,
  AppTextField,
  Badge,
  BottomActionBar,
  BottomSheet,
  Card,
  DirectionScope,
  EmptyState,
  ErrorView,
  FilterPill,
  FilterRow,
  FloatingTabBar,
  IconTile,
  InfoRow,
  JobTracker,
  LargeTitleHeader,
  ListGroup,
  ListRow,
  MonogramAvatar,
  OfflineBanner,
  PlateBadge,
  PlateInput,
  RatingInput,
  RatingStars,
  RoundButton,
  SectionHeader,
  SegmentedControl,
  SelectField,
  SkeletonList,
  StatusChip,
  StepBar,
  Text,
  Toggle,
  ToastView,
  TopBar,
  UserAvatar,
  confirmSheet,
  toast,
} from '@/components/ui';
import {
  Bell,
  Car,
  CalendarCheck,
  ChartBar,
  DotsThree,
  Drop,
  FlagCheckered,
  Gear,
  Gauge,
  MagnifyingGlass,
  Phone,
  MapPin,
  Translate,
  Tray,
  Wrench,
  CircleHalf,
  SignOut,
  Tire,
} from '@/components/ui/icons';

const STATUSES = ['IN_PROGRESS', 'CONFIRMED', 'APPROVED', 'PENDING', 'WAITING', 'COMPLETED', 'CANCELLED', 'REJECTED', 'SUSPENDED'] as const;

if (__DEV__) LogBox.ignoreAllLogs();

export default function Gallery() {
  if (!__DEV__) return <Redirect href="/" />;
  return <GalleryBody />;
}

function GalleryBody() {
  const { colors, scheme, setMode } = useTheme();
  const insets = useSafeAreaInsets();
  const [rtl, setRtl] = useState(true);
  const ar = rtl;
  const L = (a: string, e: string) => (ar ? a : e);

  const [seg, setSeg] = useState<'all' | 'up' | 'past'>('all');
  const [pill, setPill] = useState('all');
  const [on, setOn] = useState(true);
  const [phone, setPhone] = useState('');
  const [step, setStep] = useState(2);
  const [rating, setRating] = useState(4);
  const [letters, setLetters] = useState('رسط');
  const [numbers, setNumbers] = useState('742');
  const [sheet, setSheet] = useState(false);
  const [brand, setBrand] = useState<string | null>('hyundai');
  const [tab, setTab] = useState('today');

  return (
    <DirectionScope rtl={rtl}>
      <View style={{ flex: 1, direction: rtl ? 'rtl' : 'ltr', backgroundColor: colors.background, paddingTop: insets.top }}>
        {/* Controls for the gallery itself */}
        <View className="flex-row" style={{ gap: 8, paddingHorizontal: 20, paddingVertical: 8 }}>
          <View style={{ flex: 1 }}>
            <SegmentedControl options={[['light', 'Light'], ['dark', 'Dark']] as const} value={scheme} onChange={(m) => setMode(m)} />
          </View>
          <View style={{ flex: 1 }}>
            <SegmentedControl options={[['rtl', 'RTL'], ['ltr', 'LTR']] as const} value={rtl ? 'rtl' : 'ltr'} onChange={(d) => setRtl(d === 'rtl')} />
          </View>
        </View>

        <ScrollView contentContainerStyle={{ paddingBottom: 200 }}>
          <LargeTitleHeader title={L('مركز الأمانة', 'Al Amana Center')} eyebrow={L('الخميس ١٩ ديسمبر', 'Thursday, Dec 19')} actions={<RoundButton icon={Bell} dot accessibilityLabel="bell" onPress={() => undefined} />} />
          <TopBar title={L('متابعة الإصلاح', 'Repair progress')} onBack={() => undefined} actions={<RoundButton icon={DotsThree} accessibilityLabel="more" onPress={() => undefined} />} />

          <View style={{ paddingHorizontal: 20, gap: 14 }}>
            <SectionHeader label="Buttons" size="large" />
            <AppButton text={L('احجز الميعاد', 'Book appointment')} onPress={() => toast.show(L('اتحفظ', 'Saved'))} />
            <AppButton text={L('الموقع', 'Location')} icon={MapPin} variant="neutral" onPress={() => undefined} />
            <AppButton text={L('تعديل', 'Edit')} variant="outline" onPress={() => undefined} />
            <AppButton
              text={L('إلغاء الحجز', 'Cancel booking')}
              variant="destructive"
              onPress={() =>
                void confirmSheet({
                  title: L('تلغي الحجز؟', 'Cancel the booking?'),
                  message: L('هنبلّغ ورشة النور والميعاد هيتاح لحد تاني. مش هتقدر ترجع فيه.', 'We will tell Al Nour Workshop and free the slot. You can’t undo this.'),
                  confirmLabel: L('إلغاء الحجز', 'Cancel booking'),
                  destructive: true,
                }).then((ok) => toast.show(ok ? 'confirmed' : 'kept'))
              }
            />
            <AppButton text={L('مش متاح', 'Disabled')} disabled onPress={() => undefined} />
            <AppButton text="Loading" loading onPress={() => undefined} />
            <AppButton text={L('راجع الطلبات', 'Review requests')} size="large" onPress={() => undefined} />

            <SectionHeader label="Text fields" size="large" />
            <AppTextField label={L('رقم الموبايل', 'Mobile number')} prefixText="+20" keyboardType="phone-pad" value={phone} onChangeText={setPhone} placeholder="10 1234 5678" />
            <AppTextField label={L('العداد', 'Odometer')} suffixText={L('كم', 'km')} value="87400" />
            <AppTextField label={L('البريد', 'Email')} value="name@" error={L('اكتب إيميل صحيح', 'Enter a valid email')} />
            <AppTextField label={L('بحث', 'Search')} icon={MagnifyingGlass} placeholder={L('دوّر على ورشة', 'Find a workshop')} />
            <SelectField
              label={L('الماركة', 'Brand')}
              value={brand}
              onChange={setBrand}
              searchable
              options={[
                { value: 'hyundai', label: L('هيونداي', 'Hyundai'), left: <MonogramAvatar name="H" size={30} radius={15} /> },
                { value: 'kia', label: L('كيا', 'Kia'), left: <MonogramAvatar name="K" size={30} radius={15} /> },
                { value: 'toyota', label: L('تويوتا', 'Toyota'), left: <MonogramAvatar name="T" size={30} radius={15} /> },
              ]}
            />

            <SectionHeader label="Selection" size="large" />
            <SegmentedControl options={[['all', L('الكل', 'All')], ['up', L('القادمة', 'Upcoming')], ['past', L('السابقة', 'Past')]] as const} value={seg} onChange={setSeg} />
            <FilterRow>
              {[['all', L('الكل', 'All')], ['near', L('الأقرب', 'Nearest')], ['top', L('الأعلى تقييمًا', 'Top rated')], ['open', L('مفتوح دلوقتي', 'Open now')]].map(([k, l]) => (
                <FilterPill key={k} label={l!} selected={pill === k} onPress={() => setPill(k!)} />
              ))}
            </FilterRow>
            <Card>
              <ListRow title={L('الإشعارات', 'Notifications')} subtitle={L('حالة الحجز والعروض', 'Booking status and offers')} right={<Toggle value={on} onChange={setOn} accessibilityLabel="notif" />} />
            </Card>

            <SectionHeader label="Status chips" size="large" />
            <View className="flex-row flex-wrap" style={{ gap: 8 }}>
              {STATUSES.map((s) => (
                <StatusChip key={s} status={s} />
              ))}
              <Badge label="small" tone="solid" size="small" />
            </View>

            <SectionHeader label="Cards and rows" size="large" />
            <Card inverted>
              <Text style={{ color: colors.onPrimary, opacity: 0.7 }}>{L('مستنيين ردّك', 'Waiting for you')}</Text>
              <Text variant="number" style={{ color: colors.onPrimary, fontSize: 44, marginBottom: 14 }}>
                {L('٣ طلبات', '3 requests')}
              </Text>
              <AppButton text={L('راجع الطلبات', 'Review requests')} backgroundColor={colors.background} foregroundColor={colors.textPrimary} onPress={() => undefined} />
            </Card>
            <SectionHeader label={L('عام', 'General')} />
            <ListGroup>
              <ListRow icon={Translate} title={L('اللغة', 'Language')} value={L('العربية', 'Arabic')} onPress={() => undefined} />
              <ListRow icon={CircleHalf} title={L('المظهر', 'Appearance')} value={L('تلقائي', 'System')} onPress={() => undefined} />
              <ListRow icon={Drop} iconColor={categoryColors[scheme].maintenance} title={L('تغيير زيت', 'Oil change')} subtitle={L('من ٣٥٠ ج.م', 'From EGP 350')} onPress={() => undefined} />
              <ListRow icon={SignOut} title={L('تسجيل الخروج', 'Sign out')} danger onPress={() => undefined} />
            </ListGroup>
            <Card>
              <InfoRow icon={CalendarCheck} label={L('الميعاد', 'Time')} value={L('السبت ١٠:٣٠ ص', 'Sat 10:30 AM')} />
              <InfoRow icon={Gauge} label={L('العداد', 'Odometer')} value={L('٨٧٬٤٠٠ كم', '87,400 km')} />
            </Card>
            <View className="flex-row items-center" style={{ gap: 12 }}>
              <UserAvatar name="Ahmed Samir" size={52} />
              <MonogramAvatar name={L('النور', 'Nour')} size={52} radius={16} />
              <IconTile icon={Tire} color={categoryColors[scheme].tires} size={52} />
              <RatingStars rating={3.5} />
            </View>
            <RatingInput value={rating} onChange={setRating} />

            <SectionHeader label="Plate" size="large" />
            <View className="flex-row" style={{ gap: 12 }}>
              <PlateBadge letters="رسط" numbers="7423" bandColor="#6DB8FF" />
              <PlateBadge letters="ق ب" numbers="125" bandColor="#FF9933" />
            </View>
            <PlateInput letters={letters} numbers={numbers} onChangeLetters={setLetters} onChangeNumbers={setNumbers} bandColor="#6DB8FF" lettersLabel={L('الحروف', 'Letters')} numbersLabel={L('الأرقام', 'Numbers')} />

            <SectionHeader label="Job tracker" size="large" action={{ label: 'advance', onPress: () => setStep((s) => (s + 1) % 4) }} />
            <StepBar total={4} current={step} />
            <Card>
              <JobTracker
                current={step}
                steps={[
                  { key: 'c', title: L('تم تأكيد الحجز', 'Booking confirmed'), subtitle: L('الخميس ١٠:٠٠ ص', 'Thu 10:00 AM'), icon: CalendarCheck },
                  { key: 'a', title: L('العربية وصلت الورشة', 'Car arrived'), subtitle: L('١٠:٢٤ ص، استلمها أحمد', '10:24 AM, received by Ahmed'), icon: Car },
                  {
                    key: 'w',
                    title: L('جاري الإصلاح', 'Repair in progress'),
                    subtitle: L('بدأ ١٠:٤٠ ص', 'Started 10:40 AM'),
                    icon: Wrench,
                    detail: (
                      <View style={{ backgroundColor: colors.cardHighlight, borderRadius: 16, padding: 14 }}>
                        <Text style={{ color: colors.textSecondary, fontSize: 13 }}>{L('ملاحظة الفني', 'Technician note')}</Text>
                        <Text>{L('التيل الأمامي متآكل ٩٠٪', 'Front pads 90% worn')}</Text>
                      </View>
                    ),
                  },
                  { key: 'r', title: L('جاهزة للاستلام', 'Ready for pickup'), subtitle: L('هنبعتلك إشعار', 'We’ll notify you'), icon: FlagCheckered },
                ]}
              />
            </Card>

            <SectionHeader label="Tab bar" size="large" />
            <FloatingTabBar
              floating={false}
              activeKey={tab}
              onSelect={setTab}
              items={[
                { key: 'today', label: L('اليوم', 'Today'), icon: ChartBar },
                { key: 'req', label: L('الطلبات', 'Requests'), icon: Tray, badge: 3 },
                { key: 'jobs', label: L('الشغل', 'Jobs'), icon: Wrench },
                { key: 'settings', label: L('الإعدادات', 'Settings'), icon: Gear },
              ]}
            />
            <SectionHeader label="Feedback" size="large" />
            <OfflineBanner />
            <ToastView message={L('اتبعت الطلب للورشة', 'Request sent to the workshop')} kind="success" />
            <ToastView message={L('فشل الحفظ', 'Couldn’t save')} kind="error" action={{ label: L('حاول تاني', 'Retry'), onPress: () => undefined }} />
            <AppButton text="Show bottom sheet" variant="neutral" onPress={() => setSheet(true)} />
            <Card padding={0}>
              <EmptyState icon={Car} title={L('مفيش عربيات لسه', 'No cars yet')} message={L('ضيف عربيتك عشان تحجز أسرع', 'Add your car to book faster')} actionLabel={L('إضافة عربية', 'Add car')} onAction={() => undefined} />
            </Card>
            <Card padding={0}>
              <ErrorView message={L('مقدرناش نوصل للسيرفر', 'We couldn’t reach the server')} onRetry={() => undefined} />
            </Card>
            <SkeletonList count={2} />

          </View>
        </ScrollView>

        <View style={{ position: 'absolute', left: 0, right: 0, bottom: 0 }}>
        <BottomActionBar summary={{ label: L('الإجمالي التقديري', 'Estimated total'), value: L('١٬٣٠٠ ج.م', 'EGP 1,300') }}>
          <AppButton text={L('اتصل بالورشة', 'Call workshop')} icon={Phone} onPress={() => undefined} />
          <AppButton text={L('الموقع', 'Location')} icon={MapPin} variant="neutral" onPress={() => undefined} />
        </BottomActionBar>
        </View>

        <BottomSheet visible={sheet} onClose={() => setSheet(false)} title={L('رتّب حسب', 'Sort by')}>
          <ListGroup>
            <ListRow title={L('الأقرب', 'Nearest')} onPress={() => setSheet(false)} />
            <ListRow title={L('الأعلى تقييمًا', 'Top rated')} onPress={() => setSheet(false)} />
          </ListGroup>
        </BottomSheet>
      </View>
    </DirectionScope>
  );
}
