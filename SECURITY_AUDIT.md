# DEX Client App Security Audit

Date: 2026-06-17
Scope: Flutter client app only. Production Supabase data was not modified.

## Summary

The app is not ready for production until Firebase key rotation and Supabase RLS/RPC/storage policies are verified in the real backend. Several client-side defense-in-depth fixes were applied, but Flutter checks do not replace server-side authorization.

## Findings

| File path | Query/function | Risk | Current behavior | Recommended fix | Status |
| --- | --- | --- | --- | --- | --- |
| `dex_client_app/dex01-787cb-firebase-adminsdk-fbsvc-6731678a01.json` | Firebase admin service account | Critical | Admin/service-account JSON was present in the app tree. | Remove from app tree, rotate/delete the key in Firebase/Google Cloud, store only as Cloudflare secret `G_SERVICE_ACCOUNT`. | Code changed: file removed and ignore rules added. Manual key rotation required. |
| `lib/services/transaction_service.dart` | `getVisibleTransactions` | Critical | Previously had a fallback that dropped `visible_to_client` and `is_approved`. | Financial reads must always require `client_id`, `visible_to_client = true`, and `is_approved = true`; backend RLS should enforce the same. | Code changed: unsafe fallback removed. DB RLS verification required. |
| `lib/services/client_service.dart` | `getClientId`, `getClientProfile`, `verifyClientActive` | Medium | Reads client profile by `clients.user_id = currentUser.id`. | Ensure `clients` RLS allows users to select only rows where `user_id = auth.uid()`. | Manual RLS verification required. |
| `lib/services/task_service.dart` | `getClientTasks`, stats, review, revisions, requests | High | List/count queries use frontend-derived `clientId`. | `tasks` RLS must enforce client ownership by joining `clients.user_id = auth.uid()`. Add indexes on `client_id`, status/date filters. | Manual RLS verification required. |
| `lib/services/task_service.dart` | `getTaskDetails` | High | Detail route uses frontend `taskId`; attachments/comments are fetched by parent task. | Query task with both `id` and current `client_id`; RLS must also protect task, attachments, comments. | Code changed: task must match current client before child fetches. DB RLS verification required. |
| `lib/services/task_service.dart` | `createClientRequest` | High | Insert sends `client_id`, `created_by`, `project_id`, status fields from app. | RLS `WITH CHECK` must enforce own client, `created_by = auth.uid()`, same-client project, allowed client-set fields only; assignment must remain DB-triggered. | Code changed: rejects mismatched `createdBy`. DB RLS/trigger verification required. |
| `lib/services/task_service.dart` | `approveTask`, `rejectTask` RPCs | High | Uses `approve_task_safe` and `reject_task_safe`; SQL not present in this repo. | Verify RPCs validate `auth.uid()` client ownership and task state, use `SECURITY DEFINER SET search_path`, and grant only to authenticated. | Manual RPC verification required. |
| `lib/services/project_service.dart` | `getClientProjects` | High | Uses `client_projects_summary` view by `client_id`, falls back to `projects` by `client_id`. | View should be `security_invoker` or explicitly filter by `auth.uid()`; `projects` RLS must enforce client ownership. | Manual RLS/view verification required. |
| `lib/services/project_service.dart` | `getProjectDetails` | High | Detail route uses frontend `projectId`. | Query project/tasks with current `client_id`; backend RLS still required. | Code changed: project and child task reads require current client. DB RLS verification required. |
| `lib/services/account_service.dart` | `getMyAccounts` | High | Uses `client_account_summary` view by `client_id`, falls back to raw account/package query. | View should not bypass RLS; `client_accounts`, `packages`, and related transaction aggregates must be client-safe. | Manual RLS/view verification required. |
| `lib/services/schedule_service.dart` | `getClientSchedules`, `getSchedulesForDay`, `getPendingApprovalSchedules` | High | Reads schedules by frontend-derived `clientId`. | `schedules` RLS must enforce client ownership. | Manual RLS verification required. |
| `lib/services/schedule_service.dart` | `approveSchedule`, `rejectSchedule` RPCs | Medium | Uses schedule client-approval RPCs. SQL file exists in `supabase/SCHEDULE_CLIENT_APPROVAL_RPC.sql` and derives client from `auth.uid()`. | Apply/review SQL in Supabase and confirm grants remain authenticated-only. | Manual DB verification required. |
| `lib/services/notification_service.dart` | `getNotifications`, `getUnreadCount` | Medium | Reads notifications by frontend-provided user ID. | `notifications` RLS must enforce `user_id = auth.uid()`. | Manual RLS verification required. |
| `lib/services/notification_service.dart` | `markAsRead`, `markAllAsRead`, `deleteNotification` | High | ID-only mutations could update/delete guessed IDs if RLS is weak. | Scope mutations to current authenticated user and enforce RLS. | Code changed: mutations include authenticated `user_id`. DB RLS verification required. |
| `lib/services/chat_service.dart` | `getConversations` RPC | High | Uses `get_my_conversations`; SQL not present in this repo. | Verify participant-only conversations, `SECURITY DEFINER SET search_path`, and authenticated-only execute grant. | Manual RPC verification required. |
| `lib/services/chat_service.dart` | `getMessages`, `markAsRead`, realtime `messages:$conversationId` | High | Reads/subscribes by frontend `conversationId`; read-state uses frontend `userId`. | `messages` and `conversation_participants` RLS must enforce participant membership. Realtime must respect RLS. | Code changed: read-state user must match auth user. DB RLS verification required. |
| `lib/services/chat_service.dart` | `sendMessage` | High | Insert included frontend `senderId`. | Enforce `sender_id = auth.uid()` in code and RLS; verify conversation membership. | Code changed: rejects mismatched sender. DB RLS verification required. |
| `lib/services/attachment_service.dart` | `getTaskAttachments` | High | Reads attachments by frontend `taskId`. | `attachments` RLS must authorize through parent task/client. Prefer signed URLs for private files. | Manual RLS/storage verification required. |
| `lib/services/comment_service.dart` | `getTaskComments` | Medium | Reads comments by frontend `taskId`. | `comments` RLS must authorize through parent task/client. | Manual RLS verification required. |
| `lib/screens/tasks/task_details_screen.dart` | `Dio().download(attachment.fileUrl, path)` | High | Downloads raw DB-provided URL. | Use private buckets and short-lived signed URLs; validate HTTPS/trusted Supabase host and sanitize filenames. | Manual storage/RLS change required. |
| `lib/services/fcm_token_service.dart` | `saveToken`, `deleteToken` | High | Previous upsert allowed same physical token to stay linked to old/new users. | Claim/release token through security-definer RPC; enforce one active owner per token. | Code changed. DB migration required: `supabase/20260617_fcm_token_ownership_hardening.sql`. |
| `lib/services/auth_service.dart`, `lib/providers/session_cleanup_provider.dart` | logout cleanup | High | Logout previously did not reliably clear realtime channels/provider state/cache or delete Firebase token. | Stop realtime, remove Supabase channels, unlink/delete FCM token, clear app caches, invalidate session providers. | Code changed. |
| `lib/providers/notification_provider.dart` | realtime notification subscription | High | Reconnect timer could restart an old user's channel after logout. | Cancel reconnect generation on stop/dispose and use autoDispose provider. | Code changed. |
| `lib/services/force_update_service.dart` | `app_config` read | Low | Reads public app config by key. | Ensure table exposes only non-sensitive release configuration. | Manual RLS review recommended. |

## Required Supabase RLS/RPC Checks

- `clients`: `SELECT` only where `user_id = auth.uid()`.
- `tasks`: `SELECT` only own client tasks; `INSERT WITH CHECK` own `client_id`, `created_by = auth.uid()`, valid same-client `project_id`, no privileged client-set fields.
- `projects`, `schedules`, `client_accounts`, `transactions`: client-only policies; transactions must require approved/client-visible data for client role.
- `attachments`, `comments`: authorize through parent task/client ownership.
- `notifications`: `SELECT/UPDATE/DELETE` only `user_id = auth.uid()`.
- `messages`, `conversations`, `conversation_participants`: participant-only reads/inserts/updates.
- `users`: expose only safe public profile columns to authenticated clients.
- Views `client_account_summary` and `client_projects_summary`: use `security_invoker` or explicit `auth.uid()` filters.
- RPCs `approve_task_safe`, `reject_task_safe`, `get_my_conversations`: verify ownership, valid state transitions, `SECURITY DEFINER SET search_path`, revoked public execute, authenticated-only grants.
- Storage: private buckets, object policies tied to task/client ownership, signed URLs with short TTL.

## Manual Migration

Apply `supabase/20260617_fcm_token_ownership_hardening.sql` manually after reviewing active token duplicates. It creates `claim_fcm_token` and `release_fcm_token`, deactivates duplicate active token owners, and enforces one active owner per FCM token.
