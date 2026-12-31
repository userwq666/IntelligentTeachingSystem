-- ============================================================
-- 1. 班级学生关系表：一个班多名学生，一名学生最多属于一个班
-- ============================================================
CREATE TABLE class_student (
    id         BIGINT      PRIMARY KEY,
    class_id   BIGINT      NOT NULL,
    student_id BIGINT      NOT NULL,
    joined_at  TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- 关键约束：student_id 唯一，保证一个学生只能加入一个班
    CONSTRAINT uk_class_student_student UNIQUE (student_id),
    CONSTRAINT fk_cs_class   FOREIGN KEY (class_id)   REFERENCES class_info(id) ON DELETE CASCADE,
    CONSTRAINT fk_cs_student FOREIGN KEY (student_id) REFERENCES sys_user(id)
);

CREATE INDEX idx_class_student_class ON class_student(class_id);

COMMENT ON TABLE  class_student            IS '班级学生关系表：一个班可有多名学生，一名学生最多属于一个班';
COMMENT ON COLUMN class_student.id         IS '主键 ID';
COMMENT ON COLUMN class_student.class_id   IS '所属班级 ID，关联 class_info(id)，班级删除时级联删除关系';
COMMENT ON COLUMN class_student.student_id IS '学生用户 ID，关联 sys_user(id)；唯一约束保证一名学生只能加入一个班';
COMMENT ON COLUMN class_student.joined_at  IS '加入班级时间';

COMMENT ON CONSTRAINT uk_class_student_student ON class_student IS '唯一约束：一名学生最多属于一个班';
COMMENT ON CONSTRAINT fk_cs_class   ON class_student IS '外键：所属班级，随班级删除级联清理';
COMMENT ON CONSTRAINT fk_cs_student ON class_student IS '外键：学生用户';

COMMIT;