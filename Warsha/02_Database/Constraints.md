# Constraints

## Users

email unique

phone unique

---

email immutable

phone immutable

---

## Vehicles

mileage >= 0

---

1900 <= year <= current year + 1

---

unique(owner_id, plate_number)

---

vehicle model must belong to selected brand

---

## Workshops

unique(owner_id)

MVP supports one workshop per owner

---

## Reviews

rating in (1,2,3,4,5)

---

unique(booking_id)

one review per booking

---

## Bookings

service must belong to workshop

---

vehicle must belong to booking customer

---

workshop must be approved

---

## AI

maximum 50 requests per day per user

---

## Files

maximum upload size = 5MB

allowed:

jpg
jpeg
png
webp