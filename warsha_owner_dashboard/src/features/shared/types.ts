export const WORKSHOP_OWNER_ROLE = 'WORKSHOP_OWNER' as const;

export interface User { id: string; email: string; fullName: string; role: string; profileImage?: string | null; }
export interface AuthResponse { requiresOtp: boolean; accessToken: string; refreshToken: string; user?: User; }
export interface Booking { id: string; customerName: string; vehicleInfo: string; serviceName: string; bookingDate: string; bookingTime: string; status: string; notes?: string | null; }
export interface WorkingHours { dayOfWeek: number; dayName: string; isClosed: boolean; openTime?: string | null; closeTime?: string | null; }
export interface Brand { id: string; name: string; }
export interface WorkshopBranch { id: string; name: string; city?: string | null; street?: string | null; postalCode?: string | null; landmark?: string | null; mapsUrl?: string | null; latitude?: number | null; longitude?: number | null; phoneNumber?: string | null; isActive: boolean; }
export interface Workshop { id: string; name: string; description?: string | null; city?: string | null; street?: string | null; mapsUrl?: string | null; latitude?: number | null; longitude?: number | null; ratingAverage: number; reviewCount: number; approvalStatus: string; latestApprovalNotes?: string | null; isActive: boolean; isOpen: boolean; services: string[]; brands: string[]; brandIds: string[]; servesAllBrands: boolean; photos: string[]; workingHours: WorkingHours[]; branches: WorkshopBranch[]; }
export interface Review { id: string; customerName: string; rating: number; comment?: string | null; createdAt: string; reply?: { content: string }; }
export interface Notification { id: string; title: string; message: string; isRead: boolean; createdAt: string; }
export interface Dashboard { todaysBookings: number; activeJobs: number; totalCustomers: number; ratingAverage: number; reviewCount: number; recentReviews: Array<{ rating: number; comment?: string; createdAt: string }>; }
