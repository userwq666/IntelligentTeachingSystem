-- ============================================================
-- 1. 班级表：一个班只有一名负责教师
-- ============================================================
CREATE TABLE class_info (
    id         BIGINT       PRIMARY KEY,
    grade      VARCHAR(20)  NOT NULL,              -- 如 2022级
    major      VARCHAR(50)  NOT NULL,              -- 如 计算机科学与技术
    class_name VARCHAR(20)  NOT NULL,              -- 短名，如 2班
    name       VARCHAR(120) GENERATED ALWAYS AS (major || grade || class_name) STORED,
    teacher_id BIGINT       NOT NULL,              -- 应用层校验角色为 TEACHER 或 ADMIN
    created_at TIMESTAMPTZ  NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT uk_class_unique UNIQUE (major, grade, class_name),
    CONSTRAINT ck_class_grade CHECK (btrim(grade) <> ''),
    CONSTRAINT ck_class_major CHECK (btrim(major) <> ''),
    CONSTRAINT ck_class_name CHECK (btrim(class_name) <> ''),
    CONSTRAINT fk_class_teacher FOREIGN KEY (teacher_id) REFERENCES sys_user(id)
);

CREATE INDEX idx_class_teacher ON class_info(teacher_id);

COMMENT ON TABLE  class_info              IS '班级信息表：一个班只有一名负责教师';
COMMENT ON COLUMN class_info.id            IS '主键 ID';
COMMENT ON COLUMN class_info.grade         IS '年级，如 2022级';
COMMENT ON COLUMN class_info.major         IS '专业，如 计算机科学与技术';
COMMENT ON COLUMN class_info.class_name    IS '班级短名，如 2班';
COMMENT ON COLUMN class_info.name          IS '班级全名，由 major || grade || class_name 自动生成（存储型生成列）';
COMMENT ON COLUMN class_info.teacher_id    IS '负责教师用户 ID，关联 sys_user(id)；角色为 TEACHER 或 ADMIN 由应用层校验';
COMMENT ON COLUMN class_info.created_at    IS '创建时间';

COMMENT ON CONSTRAINT uk_class_unique ON class_info IS '唯一约束：同专业、同年级下班级短名不可重复';
COMMENT ON CONSTRAINT ck_class_grade  ON class_info IS '检查约束：年级不能为空白';
COMMENT ON CONSTRAINT ck_class_major  ON class_info IS '检查约束：专业不能为空白';
COMMENT ON CONSTRAINT ck_class_name   ON class_info IS '检查约束：班级短名不能为空白';
COMMENT ON CONSTRAINT fk_class_teacher ON class_info IS '外键：负责教师用户';
