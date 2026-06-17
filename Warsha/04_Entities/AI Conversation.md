# AI Conversation

## Purpose

Stores conversations between users and the AI assistant.

---

## Tables

ai_conversations

ai_messages

---

## Conversation Fields

id

user_id

vehicle_id

created_at

---

## Message Fields

id

conversation_id

role

message

created_at

---

## Relationships

Conversation

├── User

├── Vehicle

└── Messages

---

## Roles

user

assistant

---

## Business Rules

Users may only access their own conversations.

AI responses are informational only.

Every AI response must include disclaimer.

Maximum:

50 AI requests per day per user.