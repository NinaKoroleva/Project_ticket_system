
TRUNCATE TABLE notifications, ticket_links, ticket_tags, tags, time_logs, ticket_changes,
               attachments, comments, tickets, user_groups, groups,
               ticket_types, priorities, statuses, roles, users
RESTART IDENTITY CASCADE;

-- -ПОЛЬЗОВАТЕЛИ

INSERT INTO users (login, email, password_hash, last_name, first_name, middle_name, is_active, last_login_at, created_at, created_by_id, updated_at, updated_by_id) VALUES
  ('ivanov', 'ivanov@example.com', '$2b$12$test.hash.ivanov', 'Иванов', 'Иван', 'Иванович', TRUE, CURRENT_TIMESTAMP - INTERVAL '1 hours', CURRENT_TIMESTAMP - INTERVAL '180 days', NULL, CURRENT_TIMESTAMP - INTERVAL '180 days', NULL);

INSERT INTO users (login, email, password_hash, last_name, first_name, middle_name, is_active, last_login_at, created_at, created_by_id, updated_at, updated_by_id) VALUES
  ('petrova', 'petrova@example.com', '$2b$12$test.hash.petrova', 'Петрова', 'Анна', 'Сергеевна', TRUE, CURRENT_TIMESTAMP - INTERVAL '3 hours', CURRENT_TIMESTAMP - INTERVAL '170 days', 1, CURRENT_TIMESTAMP - INTERVAL '170 days', 1),
  ('sidorov', 'sidorov@example.com', '$2b$12$test.hash.sidorov', 'Сидоров', 'Алексей', 'Петрович', TRUE, CURRENT_TIMESTAMP - INTERVAL '2 hours', CURRENT_TIMESTAMP - INTERVAL '160 days', 1, CURRENT_TIMESTAMP - INTERVAL '160 days', 1),
  ('kozlova', 'kozlova@example.com', '$2b$12$test.hash.kozlova', 'Козлова', 'Мария', 'Андреевна', TRUE, CURRENT_TIMESTAMP - INTERVAL '5 hours', CURRENT_TIMESTAMP - INTERVAL '150 days', 1, CURRENT_TIMESTAMP - INTERVAL '150 days', 1),
  ('smirnov', 'smirnov@example.com', '$2b$12$test.hash.smirnov', 'Смирнов', 'Дмитрий', 'Олегович', TRUE, CURRENT_TIMESTAMP - INTERVAL '1 days', CURRENT_TIMESTAMP - INTERVAL '120 days', 1, CURRENT_TIMESTAMP - INTERVAL '120 days', 1),
  ('popova', 'popova@example.com', '$2b$12$test.hash.popova', 'Попова', 'Елена', 'Викторовна', TRUE, CURRENT_TIMESTAMP - INTERVAL '4 hours', CURRENT_TIMESTAMP - INTERVAL '100 days', 1, CURRENT_TIMESTAMP - INTERVAL '100 days', 1),
  ('kuznetsov', 'kuznetsov@example.com', '$2b$12$test.hash.kuznetsov', 'Кузнецов', 'Сергей', NULL, TRUE, CURRENT_TIMESTAMP - INTERVAL '2 days', CURRENT_TIMESTAMP - INTERVAL '90 days', 1, CURRENT_TIMESTAMP - INTERVAL '90 days', 1),
  ('vasilev', 'vasilev@example.com', '$2b$12$test.hash.vasilev', 'Васильев', 'Олег', 'Игоревич', FALSE, NULL, CURRENT_TIMESTAMP - INTERVAL '80 days', 1, CURRENT_TIMESTAMP - INTERVAL '80 days', 1);


-- РОЛИ
INSERT INTO roles (name, description, created_by_id, updated_by_id) VALUES
  ('Руководитель', 'Управляет группой и назначает исполнителей', 1, 1),
  ('Исполнитель', 'Выполняет заявки', 1, 1),
  ('Наблюдатель', 'Только просмотр заявок', 1, 1);

-- СТАТУС
INSERT INTO statuses (name, sort_order, is_final, created_by_id, updated_by_id) VALUES
  ('Новая', 1, FALSE, 1, 1),
  ('В работе', 2, FALSE, 1, 1),
  ('На проверке', 3, FALSE, 1, 1),
  ('Закрыта', 4, TRUE, 1, 1),
  ('Отклонена', 5, TRUE, 1, 1);

-- ПРИОРИТЕТНОСТЬ
INSERT INTO priorities (name, weight, created_by_id, updated_by_id) VALUES
  ('Низкий', 1, 1, 1),
  ('Обычный', 2, 1, 1),
  ('Высокий', 3, 1, 1),
  ('Критический', 4, 1, 1);

-- ТИП ЗАЯВКИ
INSERT INTO ticket_types (name, description, created_by_id, updated_by_id) VALUES
  ('Ошибка', 'Ошибка в поведении системы', 1, 1),
  ('Изменение', 'Доработка существующей функции', 1, 1),
  ('Запрос', 'Обращение пользователя', 1, 1),
  ('Задача', 'Плановая рабочая задача', 1, 1);

-- ГРУППЫ
INSERT INTO groups (name, description, parent_id, created_by_id, updated_by_id) VALUES
  ('Разработка', 'Отдел разработки', NULL, 1, 1),
  ('Backend', 'Серверная разработка', 1, 1, 1),
  ('Frontend', 'Клиентская разработка', 1, 1, 1),
  ('Тестирование', 'Контроль качества', NULL, 1, 1),
  ('Поддержка', 'Работа с обращениями', NULL, 1, 1),
  ('Аналитика', 'Сбор и анализ требований', NULL, 1, 1);

-- РОЛЬ ПОЛЬЗОВАТЕЛЯ В ГРУППЕ
INSERT INTO user_groups (user_id, group_id, role_id, start_date, end_date, created_at, created_by_id, updated_at, updated_by_id) VALUES
  (1, 1, 1, CURRENT_DATE - 180, NULL, CURRENT_TIMESTAMP - INTERVAL '180 days', 1, CURRENT_TIMESTAMP - INTERVAL '180 days', 1),
  (1, 1, 2, CURRENT_DATE - 180, NULL, CURRENT_TIMESTAMP - INTERVAL '180 days', 1, CURRENT_TIMESTAMP - INTERVAL '180 days', 1),
  (2, 5, 1, CURRENT_DATE - 170, NULL, CURRENT_TIMESTAMP - INTERVAL '170 days', 1, CURRENT_TIMESTAMP - INTERVAL '170 days', 1),
  (3, 2, 1, CURRENT_DATE - 160, NULL, CURRENT_TIMESTAMP - INTERVAL '160 days', 1, CURRENT_TIMESTAMP - INTERVAL '160 days', 1),
  (3, 2, 2, CURRENT_DATE - 160, NULL, CURRENT_TIMESTAMP - INTERVAL '160 days', 1, CURRENT_TIMESTAMP - INTERVAL '160 days', 1),
  (3, 1, 2, CURRENT_DATE - 160, NULL, CURRENT_TIMESTAMP - INTERVAL '160 days', 1, CURRENT_TIMESTAMP - INTERVAL '160 days', 1),
  (4, 3, 1, CURRENT_DATE - 150, NULL, CURRENT_TIMESTAMP - INTERVAL '150 days', 1, CURRENT_TIMESTAMP - INTERVAL '150 days', 1),
  (4, 3, 2, CURRENT_DATE - 150, NULL, CURRENT_TIMESTAMP - INTERVAL '150 days', 1, CURRENT_TIMESTAMP - INTERVAL '150 days', 1),
  (4, 1, 5, CURRENT_DATE - 150, NULL, CURRENT_TIMESTAMP - INTERVAL '150 days', 1, CURRENT_TIMESTAMP - INTERVAL '150 days', 1),
  (5, 4, 1, CURRENT_DATE - 120, NULL, CURRENT_TIMESTAMP - INTERVAL '120 days', 1, CURRENT_TIMESTAMP - INTERVAL '120 days', 1),
  (5, 4, 3, CURRENT_DATE - 120, NULL, CURRENT_TIMESTAMP - INTERVAL '120 days', 1, CURRENT_TIMESTAMP - INTERVAL '120 days', 1),
  (5, 2, 3, CURRENT_DATE - 120, CURRENT_DATE - 30, CURRENT_TIMESTAMP - INTERVAL '120 days', 1, CURRENT_TIMESTAMP - INTERVAL '30 days', 1),
  (5, 2, 3, CURRENT_DATE - 10, NULL, CURRENT_TIMESTAMP - INTERVAL '10 days', 1, CURRENT_TIMESTAMP - INTERVAL '10 days', 1),
  (5, 2, 2, CURRENT_DATE - 10, NULL, CURRENT_TIMESTAMP - INTERVAL '10 days', 1, CURRENT_TIMESTAMP - INTERVAL '10 days', 1),
  (6, 5, 2, CURRENT_DATE - 100, NULL, CURRENT_TIMESTAMP - INTERVAL '100 days', 1, CURRENT_TIMESTAMP - INTERVAL '100 days', 1),
  (7, 6, 1, CURRENT_DATE - 90, NULL, CURRENT_TIMESTAMP - INTERVAL '90 days', 1, CURRENT_TIMESTAMP - INTERVAL '90 days', 1),
  (7, 6, 4, CURRENT_DATE - 90, NULL, CURRENT_TIMESTAMP - INTERVAL '90 days', 1, CURRENT_TIMESTAMP - INTERVAL '90 days', 1),
  (8, 4, 3, CURRENT_DATE - 80, CURRENT_DATE - 20, CURRENT_TIMESTAMP - INTERVAL '80 days', 1, CURRENT_TIMESTAMP - INTERVAL '20 days', 1),
  (7, 1, 4, CURRENT_DATE - 90, CURRENT_DATE - 45, CURRENT_TIMESTAMP - INTERVAL '90 days', 1, CURRENT_TIMESTAMP - INTERVAL '45 days', 1);

-- ЗАЯВКИ
INSERT INTO tickets (ticket_number, title, description, author_id, assignee_id, group_id, status_id, priority_id, type_id, parent_id, due_at, closed_at, estimated_hours, created_at, created_by_id, updated_at, updated_by_id) VALUES
  ('TASK-0001', 'Не работает вход в личный кабинет', 'После обновления пароль не принимается', 6, 3, 2, 2, 4, 1, NULL, CURRENT_TIMESTAMP + INTERVAL '1 days', NULL, 6, CURRENT_TIMESTAMP - INTERVAL '2 days', 6, CURRENT_TIMESTAMP - INTERVAL '18 hours', 1),
  ('TASK-0002', 'Добавить экспорт отчёта в PDF', 'Нужна кнопка «Экспорт в PDF» на странице отчёта.', 7, 4, 3, 2, 2, 2, NULL, CURRENT_TIMESTAMP + INTERVAL '14 days', NULL, 16, CURRENT_TIMESTAMP - INTERVAL '10 days', 7, CURRENT_TIMESTAMP - INTERVAL '10 days', 7),
  ('TASK-0003', 'Ошибка округления при расчёте', 'Суммарное время в отчёте отличается', 5, 3, 2, 3, 3, 1, NULL, CURRENT_TIMESTAMP - INTERVAL '2 days', NULL, 4, CURRENT_TIMESTAMP - INTERVAL '8 days', 5, CURRENT_TIMESTAMP - INTERVAL '3 days', 3),
  ('TASK-0004', 'Запрос доступа', 'Новому сотруднику нужен доступ к тестовому окружению.', 6, NULL, 1, 1, 1, 3, NULL, CURRENT_TIMESTAMP + INTERVAL '7 days', NULL, 1, CURRENT_TIMESTAMP - INTERVAL '1 days', 6, CURRENT_TIMESTAMP - INTERVAL '1 days', 6),
  ('TASK-0005', 'Разработать API для списка задач', 'REST API: получение, создание и изменение заявок.', 1, 3, 2, 2, 3, 4, NULL, CURRENT_TIMESTAMP + INTERVAL '10 days', NULL, 40, CURRENT_TIMESTAMP - INTERVAL '14 days', 1, CURRENT_TIMESTAMP - INTERVAL '3 days', 3),
  ('TASK-0006', 'Описать эндпоинты API', 'Подготовить спецификацию OpenAPI.', 3, 3, 2, 4, 2, 4, 5, CURRENT_TIMESTAMP - INTERVAL '5 days', CURRENT_TIMESTAMP - INTERVAL '6 days', 8, CURRENT_TIMESTAMP - INTERVAL '13 days', 3, CURRENT_TIMESTAMP - INTERVAL '6 days', 3),
  ('TASK-0007', 'Написать автотесты для API', 'Покрыть тестами основные сценарии работы с заявками.', 3, 5, 4, 1, 2, 4, 5, CURRENT_TIMESTAMP + INTERVAL '12 days', NULL, 20, CURRENT_TIMESTAMP - INTERVAL '12 days', 3, CURRENT_TIMESTAMP - INTERVAL '12 days', 3),
  ('TASK-0008', 'Обновить дизайн страницы заявок', 'Переработать список заявок: фильтры, цветовые метки приоритета.', 7, 4, 3, 2, 2, 2, NULL, CURRENT_TIMESTAMP + INTERVAL '20 days', NULL, 24, CURRENT_TIMESTAMP - INTERVAL '6 days', 7, CURRENT_TIMESTAMP - INTERVAL '2 days', 4),
  ('TASK-0009', 'Кнопка «Сохранить» неактивна', 'Кнопка не нажимается после заполнения формы.', 6, 4, 3, 4, 3, 1, NULL, CURRENT_TIMESTAMP - INTERVAL '12 days', CURRENT_TIMESTAMP - INTERVAL '13 days', 3, CURRENT_TIMESTAMP - INTERVAL '20 days', 6, CURRENT_TIMESTAMP - INTERVAL '13 days', 4),
  ('TASK-0010', 'Составить требования к модулю уведомлений', 'Описать сценарии, каналы доставки и шаблоны сообщений.', 1, 7, 6, 3, 2, 4, NULL, CURRENT_TIMESTAMP - INTERVAL '1 days', NULL, 12, CURRENT_TIMESTAMP - INTERVAL '9 days', 1, CURRENT_TIMESTAMP - INTERVAL '1 days', 7),
  ('TASK-0011', 'Настроить резервное копирование БД', 'Ежедневный бэкап с хранением', 1, 3, 2, 1, 3, 4, NULL, CURRENT_TIMESTAMP + INTERVAL '30 days', NULL, 10, CURRENT_TIMESTAMP - INTERVAL '3 days', 1, CURRENT_TIMESTAMP - INTERVAL '3 days', 1),
  ('TASK-0012', 'ошибка входа', 'Повтор обращения TASK-0001.', 6, NULL, 5, 5, 1, 1, NULL, NULL, CURRENT_TIMESTAMP - INTERVAL '1 days', NULL, CURRENT_TIMESTAMP - INTERVAL '2 days', 6, CURRENT_TIMESTAMP - INTERVAL '1 days', 2);

-- КОММЕНТАРИИ
INSERT INTO comments (ticket_id, author_id, body, is_internal, created_at, created_by_id, updated_at, updated_by_id) VALUES
  (1, 3, 'Воспроизвёл проблему, причина в обновлённой библиотеке хеширования.', FALSE, CURRENT_TIMESTAMP - INTERVAL '1 days', 3, CURRENT_TIMESTAMP - INTERVAL '1 days', 3),
  (1, 6, 'Клиенты продолжают жаловаться, просим ускорить.', FALSE, CURRENT_TIMESTAMP - INTERVAL '20 hours', 6, CURRENT_TIMESTAMP - INTERVAL '20 hours', 6),
  (1, 1, 'Приоритет повышен до критического.', TRUE, CURRENT_TIMESTAMP - INTERVAL '18 hours', 1, CURRENT_TIMESTAMP - INTERVAL '18 hours', 1),
  (3, 5, 'Прикладываю пример данных, на которых воспроизводится ошибка.', FALSE, CURRENT_TIMESTAMP - INTERVAL '7 days', 5, CURRENT_TIMESTAMP - INTERVAL '7 days', 5),
  (3, 3, 'Исправил, жду проверки.', FALSE, CURRENT_TIMESTAMP - INTERVAL '3 days', 3, CURRENT_TIMESTAMP - INTERVAL '3 days', 3),
  (5, 1, 'Начинаем с эндпоинтов для заявок, затем комментарии.', FALSE, CURRENT_TIMESTAMP - INTERVAL '13 days', 1, CURRENT_TIMESTAMP - INTERVAL '13 days', 1),
  (9, 4, 'Проблема в CSS-свойстве, исправлено и проверено в Safari 17.', FALSE, CURRENT_TIMESTAMP - INTERVAL '13 days', 4, CURRENT_TIMESTAMP - INTERVAL '13 days', 4),
  (12, 2, 'Закрыто как дубликат TASK-0001.', FALSE, CURRENT_TIMESTAMP - INTERVAL '1 days', 2, CURRENT_TIMESTAMP - INTERVAL '1 days', 2);

-- ВЛОЖЕНИЯ
INSERT INTO attachments (ticket_id, uploader_id, file_name, file_path, file_size, mime_type, created_at, created_by_id, updated_at, updated_by_id) VALUES
  (1, 6, 'screenshot_error500.png', '/files/2026/12/screenshot_error500.png', 184320, 'image/png', CURRENT_TIMESTAMP - INTERVAL '2 days', 6, CURRENT_TIMESTAMP - INTERVAL '2 days', 6),
  (3, 5, 'test_data.xlsx', '/files/2026/12/test_data.xlsx', 52480, 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet', CURRENT_TIMESTAMP - INTERVAL '7 days', 5, CURRENT_TIMESTAMP - INTERVAL '7 days', 5),
  (6, 3, 'openapi.yaml', '/files/2026/12/openapi.yaml', 12288, 'application/x-yaml', CURRENT_TIMESTAMP - INTERVAL '6 days', 3, CURRENT_TIMESTAMP - INTERVAL '6 days', 3),
  (8, 7, 'mockup_tickets.pdf', '/files/2026/12/mockup_tickets.pdf', 734003, 'application/pdf', CURRENT_TIMESTAMP - INTERVAL '5 days', 7, CURRENT_TIMESTAMP - INTERVAL '5 days', 7);

-- ИСТОРИЯ ИЗМЕНЕНИЙ
INSERT INTO ticket_changes (ticket_id, user_id, field_name, old_value, new_value, created_at, created_by_id, updated_at, updated_by_id) VALUES
  (1, 3, 'status_id', '1', '2', CURRENT_TIMESTAMP - INTERVAL '1 days', 3, CURRENT_TIMESTAMP - INTERVAL '1 days', 3),
  (1, 1, 'priority_id', '3', '4', CURRENT_TIMESTAMP - INTERVAL '18 hours', 1, CURRENT_TIMESTAMP - INTERVAL '18 hours', 1),
  (3, 3, 'status_id', '2', '3', CURRENT_TIMESTAMP - INTERVAL '3 days', 3, CURRENT_TIMESTAMP - INTERVAL '3 days', 3),
  (6, 3, 'status_id', '2', '4', CURRENT_TIMESTAMP - INTERVAL '6 days', 3, CURRENT_TIMESTAMP - INTERVAL '6 days', 3),
  (9, 4, 'status_id', '2', '4', CURRENT_TIMESTAMP - INTERVAL '13 days', 4, CURRENT_TIMESTAMP - INTERVAL '13 days', 4),
  (4, 2, 'group_id', NULL, '1', CURRENT_TIMESTAMP - INTERVAL '1 days', 2, CURRENT_TIMESTAMP - INTERVAL '1 days', 2),
  (12, 2, 'status_id', '1', '5', CURRENT_TIMESTAMP - INTERVAL '1 days', 2, CURRENT_TIMESTAMP - INTERVAL '1 days', 2);

-- УЧЕТ ВРЕМЕНИ
INSERT INTO time_logs (ticket_id, user_id, hours, log_date, comment, created_at, created_by_id, updated_at, updated_by_id) VALUES
  (1, 3, 2.5, CURRENT_DATE - 1, 'Поиск причины ошибки', CURRENT_TIMESTAMP - INTERVAL '1 days', 3, CURRENT_TIMESTAMP - INTERVAL '1 days', 3),
  (1, 3, 1.5, CURRENT_DATE, 'Исправление и тестирование', CURRENT_TIMESTAMP - INTERVAL '0 days', 3, CURRENT_TIMESTAMP - INTERVAL '0 days', 3),
  (3, 3, 3.0, CURRENT_DATE - 4, 'Исправление расчёта', CURRENT_TIMESTAMP - INTERVAL '4 days', 3, CURRENT_TIMESTAMP - INTERVAL '4 days', 3),
  (5, 3, 8.0, CURRENT_DATE - 7, 'Проектирование API', CURRENT_TIMESTAMP - INTERVAL '7 days', 3, CURRENT_TIMESTAMP - INTERVAL '7 days', 3),
  (5, 3, 6.5, CURRENT_DATE - 3, 'Реализация эндпоинтов заявок', CURRENT_TIMESTAMP - INTERVAL '3 days', 3, CURRENT_TIMESTAMP - INTERVAL '3 days', 3),
  (6, 3, 7.0, CURRENT_DATE - 8, 'Спецификация OpenAPI', CURRENT_TIMESTAMP - INTERVAL '8 days', 3, CURRENT_TIMESTAMP - INTERVAL '8 days', 3),
  (8, 4, 5.0, CURRENT_DATE - 2, 'Макет страницы', CURRENT_TIMESTAMP - INTERVAL '2 days', 4, CURRENT_TIMESTAMP - INTERVAL '2 days', 4),
  (9, 4, 2.5, CURRENT_DATE - 14, NULL, CURRENT_TIMESTAMP - INTERVAL '14 days', 4, CURRENT_TIMESTAMP - INTERVAL '14 days', 4);

-- ТЭГ
INSERT INTO tags (name, color, created_by_id, updated_by_id) VALUES
  ('срочно', '#FF0000', 1, 1),
  ('api', '#0066CC', 1, 1),
  ('интерфейс', '#00AA55', 1, 1),
  ('безопасность', '#AA00AA', 1, 1),
  ('инфраструктура', NULL, 1, 1);

INSERT INTO ticket_tags (ticket_id, tag_id, created_by_id, updated_by_id) VALUES
  (1, 1, 1, 1),
  (1, 4, 1, 1),
  (2, 3, 7, 7),
  (3, 2, 5, 5),
  (5, 2, 1, 1),
  (6, 2, 3, 3),
  (7, 2, 3, 3),
  (8, 3, 7, 7),
  (9, 3, 6, 6),
  (11, 5, 1, 1);

-- СВЯЗЬ С ЗАЯВКАМИ
INSERT INTO ticket_links (source_id, target_id, link_type, created_by_id, updated_by_id) VALUES
  (12, 1, 'duplicates', 2, 2),
  (6, 7, 'blocks', 3, 3),
  (5, 10, 'relates', 1, 1);

-- УВЕДОМЛЕНИЯ
INSERT INTO notifications (user_id, ticket_id, message, is_read, created_at, created_by_id, updated_at, updated_by_id) VALUES
  (3, 1, 'Вам назначена заявка TASK-0001', TRUE, CURRENT_TIMESTAMP - INTERVAL '2 days', NULL, CURRENT_TIMESTAMP - INTERVAL '2 days', NULL),
  (3, 1, 'Приоритет заявки TASK-0001 изменён на «Критический»', FALSE, CURRENT_TIMESTAMP - INTERVAL '18 hours', NULL, CURRENT_TIMESTAMP - INTERVAL '18 hours', NULL),
  (6, 1, 'Статус заявки TASK-0001 изменён на «В работе»', FALSE, CURRENT_TIMESTAMP - INTERVAL '1 days', NULL, CURRENT_TIMESTAMP - INTERVAL '1 days', NULL),
  (5, 3, 'Заявка TASK-0003 передана на проверку', FALSE, CURRENT_TIMESTAMP - INTERVAL '3 days', NULL, CURRENT_TIMESTAMP - INTERVAL '3 days', NULL),
  (4, 8, 'Вам назначена заявка TASK-0008', TRUE, CURRENT_TIMESTAMP - INTERVAL '6 days', NULL, CURRENT_TIMESTAMP - INTERVAL '6 days', NULL),
  (7, 10, 'Заявка TASK-0010 передана на проверку', FALSE, CURRENT_TIMESTAMP - INTERVAL '1 days', NULL, CURRENT_TIMESTAMP - INTERVAL '1 days', NULL);

