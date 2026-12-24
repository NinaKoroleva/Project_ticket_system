-- 1. ЗАЯВКИ СО СТАТУСОМ, АВТОРОМ, ПРИОРИТЕТОМ И ИСПОЛНИТЕЛЕМ
CREATE OR REPLACE VIEW v_tickets_full AS
SELECT
    ticket.ticket_number,
    ticket.title,
    ticket_status.name AS status,
    ticket_priority.name AS priority,
    BTRIM(CONCAT_WS(' ', author.last_name, author.first_name)) AS author,
    COALESCE(
        NULLIF(BTRIM(CONCAT_WS(' ', assignee.last_name, assignee.first_name)), ''),
        'не назначен'
    ) AS assignee
FROM tickets AS ticket
JOIN statuses AS ticket_status
    ON ticket_status.id = ticket.status_id
JOIN priorities AS ticket_priority
    ON ticket_priority.id = ticket.priority_id
JOIN users AS author
    ON author.id = ticket.author_id
LEFT JOIN users AS assignee
    ON assignee.id = ticket.assignee_id;


-- 2. КОЛИЧЕСТВО ЗАЯВОК ПО СТАТУСАМ
CREATE OR REPLACE VIEW v_ticket_counts_by_status AS
SELECT
    ticket_status.name AS status,
    COUNT(ticket.id) AS tickets_count,
    ticket_status.sort_order
FROM statuses AS ticket_status
LEFT JOIN tickets AS ticket
    ON ticket.status_id = ticket_status.id
GROUP BY
    ticket_status.id,
    ticket_status.name,
    ticket_status.sort_order;


-- 3. ЗАЯВКИ БЕЗ ИСПОЛНИТЕЛЯ
CREATE OR REPLACE VIEW v_tickets_without_assignee AS
SELECT
    ticket.ticket_number,
    ticket.title,
    ticket.created_at
FROM tickets AS ticket
WHERE ticket.assignee_id IS NULL;


-- 4. ПРОСРОЧЕННЫЕ НЕЗАВЕРШЁННЫЕ ЗАЯВКИ
CREATE OR REPLACE VIEW v_overdue_tickets AS
SELECT
    ticket.ticket_number,
    ticket.title,
    ticket.due_at,
    ticket_status.name AS status
FROM tickets AS ticket
JOIN statuses AS ticket_status
    ON ticket_status.id = ticket.status_id
WHERE ticket.due_at < CURRENT_TIMESTAMP
  AND ticket_status.is_final = FALSE;


-- 5. КОЛИЧЕСТВО ЗАЯВОК В КАЖДОЙ ГРУППЕ
CREATE OR REPLACE VIEW v_ticket_counts_by_group AS
SELECT
    ticket_group.name AS group_name,
    COUNT(ticket.id) AS tickets_count
FROM groups AS ticket_group
LEFT JOIN tickets AS ticket
    ON ticket.group_id = ticket_group.id
GROUP BY
    ticket_group.id,
    ticket_group.name;


-- 6. ДЕЙСТВУЮЩИЕ ГРУППЫ ПОЛЬЗОВАТЕЛЕЙ И ИХ РОЛИ
CREATE OR REPLACE VIEW v_current_user_groups AS
SELECT
    app_user.login,
    BTRIM(CONCAT_WS(' ', app_user.last_name, app_user.first_name)) AS full_name,
    user_group.name AS group_name,
    STRING_AGG(DISTINCT user_role.name, ', ' ORDER BY user_role.name) AS roles_in_group
FROM user_groups AS membership
JOIN users AS app_user
    ON app_user.id = membership.user_id
JOIN groups AS user_group
    ON user_group.id = membership.group_id
JOIN roles AS user_role
    ON user_role.id = membership.role_id
WHERE membership.end_date IS NULL
GROUP BY
    app_user.id,
    app_user.login,
    app_user.last_name,
    app_user.first_name,
    user_group.id,
    user_group.name;


-- 7. ПЛАНОВАЯ И ФАКТИЧЕСКАЯ ТРУДОЁМКОСТЬ

CREATE OR REPLACE VIEW v_ticket_effort AS
SELECT
    ticket.ticket_number,
    ticket.title,
    ticket.estimated_hours AS planned_hours,
    COALESCE(SUM(time_log.hours), 0) AS spent_hours
FROM tickets AS ticket
LEFT JOIN time_logs AS time_log
    ON time_log.ticket_id = ticket.id
GROUP BY
    ticket.id,
    ticket.ticket_number,
    ticket.title,
    ticket.estimated_hours
HAVING COALESCE(SUM(time_log.hours), 0) > 0;


-- 8. ПОДЗАДАЧИ ЗАЯВКИ TASK-0005
CREATE OR REPLACE VIEW v_task_0005_subtasks AS
SELECT
    parent_ticket.ticket_number AS parent_ticket,
    child_ticket.ticket_number AS subtask,
    child_ticket.title,
    child_status.name AS status
FROM tickets AS child_ticket
JOIN tickets AS parent_ticket
    ON parent_ticket.id = child_ticket.parent_id
JOIN statuses AS child_status
    ON child_status.id = child_ticket.status_id
WHERE parent_ticket.ticket_number = 'TASK-0005';


-- 9. ЗАЯВКИ С ТЕГАМИ
CREATE OR REPLACE VIEW v_tickets_with_tags AS
SELECT
    ticket.ticket_number,
    ticket.title,
    ticket_tag.name AS tag
FROM tickets AS ticket
JOIN ticket_tags AS ticket_tag_link
    ON ticket_tag_link.ticket_id = ticket.id
JOIN tags AS ticket_tag
    ON ticket_tag.id = ticket_tag_link.tag_id;


-- 10. ОБСУЖДЕНИЕ ЗАЯВКИ TASK-0001
CREATE OR REPLACE VIEW v_task_0001_comments AS
SELECT
    ticket_comment.created_at,
    BTRIM(CONCAT_WS(' ', comment_author.last_name, comment_author.first_name)) AS author,
    ticket_comment.body,
    ticket_comment.is_internal
FROM comments AS ticket_comment
JOIN tickets AS ticket
    ON ticket.id = ticket_comment.ticket_id
JOIN users AS comment_author
    ON comment_author.id = ticket_comment.author_id
WHERE ticket.ticket_number = 'TASK-0001';


-- 11. НАГРУЗКА НА ИСПОЛНИТЕЛЕЙ
CREATE OR REPLACE VIEW v_assignee_workload AS
SELECT
    BTRIM(CONCAT_WS(' ', assignee.last_name, assignee.first_name)) AS assignee,
    COUNT(ticket.id) AS open_tickets
FROM users AS assignee
JOIN tickets AS ticket
    ON ticket.assignee_id = assignee.id
JOIN statuses AS ticket_status
    ON ticket_status.id = ticket.status_id
WHERE ticket_status.is_final = FALSE
GROUP BY
    assignee.id,
    assignee.last_name,
    assignee.first_name;


-- 12. КОЛИЧЕСТВО НЕПРОЧИТАННЫХ УВЕДОМЛЕНИЙ
CREATE OR REPLACE VIEW v_unread_notifications AS
SELECT
    notification_owner.login,
    COUNT(*) AS unread_count
FROM notifications AS notification
JOIN users AS notification_owner
    ON notification_owner.id = notification.user_id
WHERE notification.is_read = FALSE
GROUP BY
    notification_owner.id,
    notification_owner.login;


-- 13. ИСТОРИЯ ИЗМЕНЕНИЙ ЗАЯВКИ TASK-0001
CREATE OR REPLACE VIEW v_task_0001_change_history AS
SELECT
    ticket_change.created_at,
    change_author.login AS changed_by,
    ticket_change.field_name,
    ticket_change.old_value,
    ticket_change.new_value
FROM ticket_changes AS ticket_change
JOIN tickets AS ticket
    ON ticket.id = ticket_change.ticket_id
JOIN users AS change_author
    ON change_author.id = ticket_change.user_id
WHERE ticket.ticket_number = 'TASK-0001';


-- 14. ИСТОРИЯ УЧАСТИЯ ПОЛЬЗОВАТЕЛЯ SMIRNOV В ГРУППАХ
CREATE OR REPLACE VIEW v_smirnov_group_history AS
SELECT
    BTRIM(CONCAT_WS(' ', app_user.last_name, app_user.first_name)) AS full_name,
    user_group.name AS group_name,
    user_role.name AS role_name,
    membership.start_date,
    membership.end_date,
    CASE
        WHEN membership.end_date IS NULL THEN 'действует'
        ELSE 'завершена'
    END AS state
FROM user_groups AS membership
JOIN users AS app_user
    ON app_user.id = membership.user_id
JOIN groups AS user_group
    ON user_group.id = membership.group_id
JOIN roles AS user_role
    ON user_role.id = membership.role_id
WHERE app_user.login = 'smirnov';


-- 15. УЧАСТНИКИ ГРУППЫ BACKEND ЗА ПОСЛЕДНИЕ 45 ДНЕЙ
CREATE OR REPLACE VIEW v_backend_members_45_days AS
SELECT
    BTRIM(CONCAT_WS(' ', app_user.last_name, app_user.first_name)) AS full_name,
    user_role.name AS role_name,
    membership.start_date,
    membership.end_date
FROM user_groups AS membership
JOIN users AS app_user
    ON app_user.id = membership.user_id
JOIN groups AS user_group
    ON user_group.id = membership.group_id
JOIN roles AS user_role
    ON user_role.id = membership.role_id
WHERE user_group.name = 'Backend'
  AND membership.start_date <= CURRENT_DATE - 45
  AND (
      membership.end_date IS NULL
      OR membership.end_date >= CURRENT_DATE - 45
  );


-- 16. КТО СОЗДАЛ И КТО ПОСЛЕДНИМ ИЗМЕНИЛ ЗАЯВКУ
CREATE OR REPLACE VIEW v_ticket_audit AS
SELECT
    ticket.ticket_number,
    ticket.created_at,
    creator.login AS created_by,
    ticket.updated_at,
    editor.login AS updated_by
FROM tickets AS ticket
LEFT JOIN users AS creator
    ON creator.id = ticket.created_by_id
LEFT JOIN users AS editor
    ON editor.id = ticket.updated_by_id;


-- 17. ПОЛЬЗОВАТЕЛИ С БОЛЕЕ ЧЕМ ОДНОЙ ДЕЙСТВУЮЩЕЙ РОЛЬЮ В ГРУППЕ
CREATE OR REPLACE VIEW v_users_with_multiple_roles AS
SELECT
    app_user.login,
    user_group.name AS group_name,
    COUNT(DISTINCT membership.role_id) AS roles_count
FROM user_groups AS membership
JOIN users AS app_user
    ON app_user.id = membership.user_id
JOIN groups AS user_group
    ON user_group.id = membership.group_id
WHERE membership.end_date IS NULL
GROUP BY
    app_user.id,
    app_user.login,
    user_group.id,
    user_group.name
HAVING COUNT(DISTINCT membership.role_id) > 1;



-- SELECT * FROM v_tickets_full ORDER BY ticket_number;
-- SELECT status, tickets_count FROM v_ticket_counts_by_status ORDER BY sort_order;
-- SELECT * FROM v_tickets_without_assignee ORDER BY created_at;
-- SELECT * FROM v_overdue_tickets ORDER BY due_at;
-- SELECT * FROM v_ticket_counts_by_group ORDER BY tickets_count DESC, group_name;
-- SELECT * FROM v_current_user_groups ORDER BY login, group_name;
-- SELECT * FROM v_ticket_effort ORDER BY spent_hours DESC;
-- SELECT * FROM v_task_0005_subtasks;
-- SELECT * FROM v_tickets_with_tags ORDER BY tag, ticket_number;
-- SELECT * FROM v_task_0001_comments ORDER BY created_at;
-- SELECT * FROM v_assignee_workload ORDER BY open_tickets DESC;
-- SELECT * FROM v_unread_notifications ORDER BY unread_count DESC;
-- SELECT * FROM v_task_0001_change_history ORDER BY created_at;
-- SELECT * FROM v_smirnov_group_history ORDER BY start_date, group_name, role_name;
-- SELECT * FROM v_backend_members_45_days ORDER BY full_name, role_name;
-- SELECT * FROM v_ticket_audit ORDER BY ticket_number;
-- SELECT * FROM v_users_with_multiple_roles ORDER BY roles_count DESC, login;
