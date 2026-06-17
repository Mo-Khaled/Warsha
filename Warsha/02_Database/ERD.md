# ERD

```mermaid
erDiagram

USERS {
 uuid id
 string provider
 string phone
 string email
 string full_name
 uuid role_id
}

VEHICLES {
 uuid id
 uuid owner_id
 uuid brand_id
 uuid model_id
 int year
 string plate_number
 int mileage
}

WORKSHOPS {
 uuid id
 uuid owner_id
 string name
 string address
 string approval_status
}

BOOKINGS {
 uuid id
 uuid customer_id
 uuid vehicle_id
 uuid workshop_id
 uuid service_id
 string status
}

JOBS {
 uuid id
 uuid booking_id
 string status
}

REVIEWS {
 uuid id
 uuid booking_id
 int rating
}

NOTIFICATIONS {
 uuid id
 uuid user_id
 string type
}

AI_CONVERSATIONS {
 uuid id
 uuid user_id
 uuid vehicle_id
}

USERS ||--o{ VEHICLES : owns

USERS ||--o{ BOOKINGS : creates

USERS ||--o{ NOTIFICATIONS : receives

USERS ||--o{ AI_CONVERSATIONS : owns

VEHICLES ||--o{ BOOKINGS : used_for

VEHICLES ||--o{ AI_CONVERSATIONS : discussed_in

WORKSHOPS ||--o{ BOOKINGS : receives

WORKSHOPS ||--o{ REVIEWS : receives

BOOKINGS ||--|| JOBS : creates

BOOKINGS ||--|| REVIEWS : receives
```