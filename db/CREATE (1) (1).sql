
DROP TABLE IF EXISTS notifications CASCADE;
DROP TABLE IF EXISTS ticket_links CASCADE;
DROP TABLE IF EXISTS ticket_tags CASCADE;
DROP TABLE IF EXISTS tags CASCADE;
DROP TABLE IF EXISTS time_logs CASCADE;
DROP TABLE IF EXISTS ticket_changes CASCADE;
DROP TABLE IF EXISTS attachments CASCADE;
DROP TABLE IF EXISTS comments CASCADE;
DROP TABLE IF EXISTS tickets CASCADE;
DROP TABLE IF EXISTS user_groups CASCADE;
DROP TABLE IF EXISTS groups CASCADE;
DROP TABLE IF EXISTS user_roles CASCADE;
DROP TABLE IF EXISTS users CASCADE;
DROP TABLE IF EXISTS ticket_types CASCADE;
DROP TABLE IF EXISTS priorities CASCADE;
DROP TABLE IF EXISTS statuses CASCADE;
DROP TABLE IF EXISTS roles CASCADE;
DROP FUNCTION IF EXISTS set_updated_at() CASCADE;


-- ПОЛЬЗОВАТЕЛИ
CREATE TABLE users (
    id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    login           VARCHAR(50) NOT NULL UNIQUE,
    email           VARCHAR(255) NOT NULL UNIQUE,
    password_hash   VARCHAR(255) NOT NULL,
    last_name       VARCHAR(100) NOT NULL,
    first_name      VARCHAR(100) NOT NULL,
    middle_name     VARCHAR(100),
    is_active       BOOLEAN NOT NULL DEFAULT TRUE,
    last_login_at   TIMESTAMP,
    created_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by_id   BIGINT REFERENCES users(id) ON DELETE SET NULL,
    updated_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by_id   BIGINT REFERENCES users(id) ON DELETE SET NULL
);

-- РОЛИ ПОЛЬЗОВАТЕЛЕЙ
CREATE TABLE roles (
    id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name            VARCHAR(50) NOT NULL UNIQUE,
    description     VARCHAR(255),
    created_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by_id   BIGINT REFERENCES users(id) ON DELETE SET NULL,
    updated_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by_id   BIGINT REFERENCES users(id) ON DELETE SET NULL
);

-- СТАТУСЫ
CREATE TABLE statuses (
    id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name            VARCHAR(50) NOT NULL UNIQUE,
    sort_order      INT NOT NULL DEFAULT 0,
    is_final        BOOLEAN NOT NULL DEFAULT FALSE,
    created_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by_id   BIGINT REFERENCES users(id) ON DELETE SET NULL,
    updated_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by_id   BIGINT REFERENCES users(id) ON DELETE SET NULL
);

-- ПРИОРИТЕТНОСТЬ
CREATE TABLE priorities (
    id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name            VARCHAR(50) NOT NULL UNIQUE,
    weight          INT NOT NULL,
    created_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by_id   BIGINT REFERENCES users(id) ON DELETE SET NULL,
    updated_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by_id   BIGINT REFERENCES users(id) ON DELETE SET NULL
);

-- ТИП ЗАЯВКИ
CREATE TABLE ticket_types (
    id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name            VARCHAR(50) NOT NULL UNIQUE,
    description     VARCHAR(255),
    created_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by_id   BIGINT REFERENCES users(id) ON DELETE SET NULL,
    updated_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by_id   BIGINT REFERENCES users(id) ON DELETE SET NULL
);

-- ГРУППЫ ПОЛЬЗОВАТЕЛЕЙ
CREATE TABLE groups (
    id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name            VARCHAR(100) NOT NULL UNIQUE,
    description     TEXT,
    parent_id       BIGINT REFERENCES groups(id) ON DELETE SET NULL,
    created_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by_id   BIGINT REFERENCES users(id) ON DELETE SET NULL,
    updated_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by_id   BIGINT REFERENCES users(id) ON DELETE SET NULL
);

-- ПОЛЬЗОВАТЕЛЬ ГРУППА
CREATE TABLE user_groups (
    id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id         BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    group_id        BIGINT NOT NULL REFERENCES groups(id) ON DELETE CASCADE,
    role_id         BIGINT NOT NULL REFERENCES roles(id) ON DELETE RESTRICT,
    start_date      DATE NOT NULL DEFAULT CURRENT_DATE,
    end_date        DATE,
    created_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by_id   BIGINT REFERENCES users(id) ON DELETE SET NULL,
    updated_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by_id   BIGINT REFERENCES users(id) ON DELETE SET NULL,
    UNIQUE (user_id, group_id, role_id, start_date),
    CHECK (end_date IS NULL OR end_date >= start_date)
);

-- ЗАДАЧИ
CREATE TABLE tickets (
    id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ticket_number   VARCHAR(20) NOT NULL UNIQUE,
    title           VARCHAR(255) NOT NULL,
    description     TEXT,
    author_id       BIGINT NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    assignee_id     BIGINT REFERENCES users(id) ON DELETE SET NULL,
    group_id        BIGINT REFERENCES groups(id) ON DELETE SET NULL,
    status_id       BIGINT NOT NULL REFERENCES statuses(id) ON DELETE RESTRICT,
    priority_id     BIGINT NOT NULL REFERENCES priorities(id) ON DELETE RESTRICT,
    type_id         BIGINT NOT NULL REFERENCES ticket_types(id) ON DELETE RESTRICT,
    parent_id       BIGINT REFERENCES tickets(id) ON DELETE SET NULL,
    due_at          TIMESTAMP,
    closed_at       TIMESTAMP,
    estimated_hours NUMERIC(6,2) CHECK (estimated_hours >= 0),
    created_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by_id   BIGINT REFERENCES users(id) ON DELETE SET NULL,
    updated_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by_id   BIGINT REFERENCES users(id) ON DELETE SET NULL,
    CHECK (closed_at IS NULL OR closed_at >= created_at)
);

-- КОММЕНТАРИИ
CREATE TABLE comments (
    id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ticket_id       BIGINT NOT NULL REFERENCES tickets(id) ON DELETE CASCADE,
    author_id       BIGINT NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    body            TEXT NOT NULL,
    is_internal     BOOLEAN NOT NULL DEFAULT FALSE,
    created_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by_id   BIGINT REFERENCES users(id) ON DELETE SET NULL,
    updated_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by_id   BIGINT REFERENCES users(id) ON DELETE SET NULL
);

-- ВЛОЖЕНИЯ
CREATE TABLE attachments (
    id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ticket_id       BIGINT NOT NULL REFERENCES tickets(id) ON DELETE CASCADE,
    uploader_id     BIGINT NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    file_name       VARCHAR(255) NOT NULL,
    file_path       VARCHAR(500) NOT NULL,
    file_size       BIGINT CHECK (file_size >= 0),
    mime_type       VARCHAR(100),
    created_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by_id   BIGINT REFERENCES users(id) ON DELETE SET NULL,
    updated_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by_id   BIGINT REFERENCES users(id) ON DELETE SET NULL
);

-- ИСТОРИЯ ИЗМЕНЕНИЙ
CREATE TABLE ticket_changes (
    id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ticket_id       BIGINT NOT NULL REFERENCES tickets(id) ON DELETE CASCADE,
    user_id         BIGINT NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    field_name      VARCHAR(50) NOT NULL,
    old_value       TEXT,
    new_value       TEXT,
    created_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by_id   BIGINT REFERENCES users(id) ON DELETE SET NULL,
    updated_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by_id   BIGINT REFERENCES users(id) ON DELETE SET NULL
);

-- УЧЕТ ВРЕМЕНИ
CREATE TABLE time_logs (
    id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ticket_id       BIGINT NOT NULL REFERENCES tickets(id) ON DELETE CASCADE,
    user_id         BIGINT NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    hours           NUMERIC(5,2) NOT NULL CHECK (hours > 0),
    log_date        DATE NOT NULL DEFAULT CURRENT_DATE,
    comment         VARCHAR(255),
    created_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by_id   BIGINT REFERENCES users(id) ON DELETE SET NULL,
    updated_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by_id   BIGINT REFERENCES users(id) ON DELETE SET NULL
);

-- КЛАССИФИКАЦИЯЧ
CREATE TABLE tags (
    id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name            VARCHAR(50) NOT NULL UNIQUE,
    color           VARCHAR(7),
    created_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by_id   BIGINT REFERENCES users(id) ON DELETE SET NULL,
    updated_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by_id   BIGINT REFERENCES users(id) ON DELETE SET NULL
);


CREATE TABLE ticket_tags (
    ticket_id       BIGINT NOT NULL REFERENCES tickets(id) ON DELETE CASCADE,
    tag_id          BIGINT NOT NULL REFERENCES tags(id) ON DELETE CASCADE,
    created_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by_id   BIGINT REFERENCES users(id) ON DELETE SET NULL,
    updated_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by_id   BIGINT REFERENCES users(id) ON DELETE SET NULL,
    PRIMARY KEY (ticket_id, tag_id)
);

-- СВЯЗБ ЗАЯВОК
CREATE TABLE ticket_links (
    source_id       BIGINT NOT NULL REFERENCES tickets(id) ON DELETE CASCADE,
    target_id       BIGINT NOT NULL REFERENCES tickets(id) ON DELETE CASCADE,
    link_type       VARCHAR(20) NOT NULL CHECK (link_type IN ('blocks', 'duplicates', 'relates')),
    created_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by_id   BIGINT REFERENCES users(id) ON DELETE SET NULL,
    updated_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by_id   BIGINT REFERENCES users(id) ON DELETE SET NULL,
    PRIMARY KEY (source_id, target_id, link_type),
    CHECK (source_id <> target_id)
);

-- УВЕДОМЛЕНИЯ
CREATE TABLE notifications (
    id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id         BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    ticket_id       BIGINT REFERENCES tickets(id) ON DELETE CASCADE,
    message         TEXT NOT NULL,
    is_read         BOOLEAN NOT NULL DEFAULT FALSE,
    created_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by_id   BIGINT REFERENCES users(id) ON DELETE SET NULL,
    updated_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by_id   BIGINT REFERENCES users(id) ON DELETE SET NULL
);

CREATE INDEX idx_user_groups_user_id      ON user_groups(user_id);
CREATE INDEX idx_user_groups_group_id     ON user_groups(group_id);
CREATE INDEX idx_user_groups_role_id      ON user_groups(role_id);
CREATE INDEX idx_tickets_assignee_id      ON tickets(assignee_id);
CREATE INDEX idx_tickets_author_id        ON tickets(author_id);
CREATE INDEX idx_tickets_group_id         ON tickets(group_id);
CREATE INDEX idx_tickets_status_id        ON tickets(status_id);
CREATE INDEX idx_tickets_due_at           ON tickets(due_at);
CREATE INDEX idx_comments_ticket_id       ON comments(ticket_id);
CREATE INDEX idx_ticket_changes_ticket_id ON ticket_changes(ticket_id);
CREATE INDEX idx_time_logs_ticket_id      ON time_logs(ticket_id);
CREATE INDEX idx_notifications_user_id    ON notifications(user_id, is_read);

-- ОБНОВЛЕНИЕ updated_at ПРИ  ИЗМЕНЕНИИ ЗАПИСИ
CREATE FUNCTION set_updated_at() RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at := CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_users_set_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE PROCEDURE set_updated_at();
CREATE TRIGGER trg_roles_set_updated_at BEFORE UPDATE ON roles
    FOR EACH ROW EXECUTE PROCEDURE set_updated_at();
CREATE TRIGGER trg_statuses_set_updated_at BEFORE UPDATE ON statuses
    FOR EACH ROW EXECUTE PROCEDURE set_updated_at();
CREATE TRIGGER trg_priorities_set_updated_at BEFORE UPDATE ON priorities
    FOR EACH ROW EXECUTE PROCEDURE set_updated_at();
CREATE TRIGGER trg_ticket_types_set_updated_at BEFORE UPDATE ON ticket_types
    FOR EACH ROW EXECUTE PROCEDURE set_updated_at();
CREATE TRIGGER trg_groups_set_updated_at BEFORE UPDATE ON groups
    FOR EACH ROW EXECUTE PROCEDURE set_updated_at();
CREATE TRIGGER trg_user_groups_set_updated_at BEFORE UPDATE ON user_groups
    FOR EACH ROW EXECUTE PROCEDURE set_updated_at();
CREATE TRIGGER trg_tickets_set_updated_at BEFORE UPDATE ON tickets
    FOR EACH ROW EXECUTE PROCEDURE set_updated_at();
CREATE TRIGGER trg_comments_set_updated_at BEFORE UPDATE ON comments
    FOR EACH ROW EXECUTE PROCEDURE set_updated_at();
CREATE TRIGGER trg_attachments_set_updated_at BEFORE UPDATE ON attachments
    FOR EACH ROW EXECUTE PROCEDURE set_updated_at();
CREATE TRIGGER trg_ticket_changes_set_updated_at BEFORE UPDATE ON ticket_changes
    FOR EACH ROW EXECUTE PROCEDURE set_updated_at();
CREATE TRIGGER trg_time_logs_set_updated_at BEFORE UPDATE ON time_logs
    FOR EACH ROW EXECUTE PROCEDURE set_updated_at();
CREATE TRIGGER trg_tags_set_updated_at BEFORE UPDATE ON tags
    FOR EACH ROW EXECUTE PROCEDURE set_updated_at();
CREATE TRIGGER trg_ticket_tags_set_updated_at BEFORE UPDATE ON ticket_tags
    FOR EACH ROW EXECUTE PROCEDURE set_updated_at();
CREATE TRIGGER trg_ticket_links_set_updated_at BEFORE UPDATE ON ticket_links
    FOR EACH ROW EXECUTE PROCEDURE set_updated_at();
CREATE TRIGGER trg_notifications_set_updated_at BEFORE UPDATE ON notifications
    FOR EACH ROW EXECUTE PROCEDURE set_updated_at();
