// @generated automatically by Diesel CLI.

pub mod sql_types {
    #[derive(diesel::query_builder::QueryId, diesel::sql_types::SqlType)]
    #[diesel(postgres_type(name = "task_status"))]
    pub struct TaskStatus;
}

diesel::table! {
    use diesel::sql_types::*;
    use super::sql_types::TaskStatus;

    tasks (id) {
        id -> Uuid,
        project_id -> Uuid,
        status -> TaskStatus,
        #[max_length = 255]
        title -> Varchar,
        description -> Nullable<Text>,
        priority -> Int2,
        tags -> Array<Nullable<Text>>,
        metadata -> Nullable<Jsonb>,
        due_date -> Nullable<Timestamptz>,
        created_at -> Timestamptz,
        updated_at -> Timestamptz,
        is_active -> Bool,
    }
}
