use diesel::pg::Pg;
use chrono::{DateTime, Utc};
use diesel::prelude::*;
use serde::{Deserialize, Serialize};
use serde_json::Value;
use uuid::Uuid;

#[derive(diesel_derive_enum::DbEnum, Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
#[ExistingTypePath = "crate::schema::sql_types::TaskStatus"]
pub enum TaskStatus {
    Pending,
    InProgress,
    AwaitingReview,
    Complete,
    Blocked,
}

#[derive(Debug, Clone, Queryable, Selectable, Serialize, Deserialize, )]
#[diesel(check_for_backend(Pg))]
#[diesel(table_name = crate::schema::tasks)]
pub struct Task {
    pub id: Uuid,
    pub project_id: Uuid,
    pub status: TaskStatus,
    pub title: String,
    pub description: Option<String>,
    pub priority: i16,
    pub tags: Vec<Option<String>>,
    pub metadata: Option<Value>,
    pub due_date: Option<DateTime<Utc>>,
    pub created_at: DateTime<Utc>,
    pub updated_at: DateTime<Utc>,
    pub is_active: bool,
}
