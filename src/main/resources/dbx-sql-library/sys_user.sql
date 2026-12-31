-- ============================================================
-- 一、建表（表已存在时跳过本部分）
-- ============================================================
CREATE TABLE sys_user (
    id         BIGINT       PRIMARY KEY,
    username   VARCHAR(50)  NOT NULL,
    password   VARCHAR(100) NOT NULL,
    name       VARCHAR(50)  NOT NULL,
    role       VARCHAR(16)  NOT NULL,
    enabled    BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ  NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT ck_sys_user_username CHECK (btrim(username) <> ''),
    CONSTRAINT ck_sys_user_name CHECK (btrim(name) <> ''),
    CONSTRAINT ck_sys_user_role CHECK (role IN ('ADMIN', 'TEACHER', 'STUDENT'))
);

COMMENT ON TABLE  sys_user             IS '用户表：管理员创建账号并指定角色，不开放注册';
COMMENT ON COLUMN sys_user.username    IS '登录账号，同时即学号（学生）/职工号（教师）/管理员账号；全校唯一';
COMMENT ON COLUMN sys_user.password    IS 'BCrypt 哈希，不存明文';
COMMENT ON COLUMN sys_user.name        IS '名称';
COMMENT ON COLUMN sys_user.role        IS '身份：ADMIN / TEACHER / STUDENT';
COMMENT ON COLUMN sys_user.enabled     IS '是否启用，FALSE 为禁用';

-- ============================================================
-- 二、已有库升级：删除被取代的约束和索引
--     新建库执行也安全（IF EXISTS 不报错）。
-- ============================================================
ALTER TABLE sys_user DROP CONSTRAINT IF EXISTS uk_sys_user_username;
DROP INDEX IF EXISTS idx_sys_user_enabled_true;
DROP INDEX IF EXISTS idx_sys_user_role;

-- ============================================================
-- 三、最终索引（3 条）
-- ============================================================

-- 建唯一索引前先检查大小写重复的存量账号；预期无返回行。
SELECT lower(username) AS account,
       count(*) AS cnt,
       string_agg(username, ', ' ORDER BY username) AS existing
FROM sys_user
GROUP BY lower(username)
HAVING count(*) > 1;

-- 1. 账号大小写不敏感唯一索引：Admin 与 admin 视为同一账号。
--    登录查询使用 WHERE lower(username) = lower(?) 命中本索引。
CREATE UNIQUE INDEX uk_sys_user_username_lower
    ON sys_user (lower(username));

-- 2. 角色 + 启用状态复合索引：支撑“按角色筛选 + 仅启用”的组合查询，
--    最左前缀 role 同时覆盖仅按角色筛选，不再单建 idx_sys_user_role。
CREATE INDEX idx_sys_user_role_enabled
    ON sys_user (role, enabled);

-- 3. 创建时间索引：支撑按创建时间排序、时间范围统计。
--    单列 B-tree 可反向扫描，无需 DESC；不需要时间排序/统计时可删除本条。
CREATE INDEX idx_sys_user_created_at
    ON sys_user (created_at);
