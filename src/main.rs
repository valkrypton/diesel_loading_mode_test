use crate::model::Task;
use crate::schema::tasks::dsl::tasks;
use diesel::connection::DefaultLoadingMode;
use diesel::pg::PgRowByRowLoadingMode;
use diesel::{Connection, PgConnection, RunQueryDsl, sql_query};
use std::env;
use std::time::Instant;

pub mod model;
pub mod schema;

fn main() {
    let mut connection = establish_connection();
    let now = Instant::now();
    let _tasks_default = load_task_default_mode(&mut connection);
    println!("Default loading mode took {:?}", now.elapsed());
    let now = Instant::now();
    let _tasks_row_by_row = load_task_row_by_row_mode(&mut connection);
    println!("Row by row loading mode took {:?}", now.elapsed());
}

pub fn establish_connection() -> PgConnection {
    dotenvy::dotenv().ok();
    let database_url = env::var("DATABASE_URL").expect("DATABASE_URL must be set");
    PgConnection::establish(&database_url)
        .unwrap_or_else(|_| panic!("Error connecting to {}", database_url))
}

pub fn load_task_default_mode(conn: &mut PgConnection) -> Vec<Task> {
    let iter = tasks
        .load_iter::<Task, DefaultLoadingMode>(conn)
        .unwrap();
    iter.map(|r|{
        let mut r = r.unwrap();
        r.description = None;
        r
    }).collect::<Vec<Task>>()

}

pub fn load_task_row_by_row_mode(conn: &mut PgConnection) -> Vec<Task> {
    let iter = tasks
        .load_iter::<Task, PgRowByRowLoadingMode>(conn)
        .unwrap();
    iter.map(|r|{
        let mut r = r.unwrap();
        r.description = None;
        r
    }).collect::<Vec<Task>>()
}

pub fn insert_task_records(conn: &mut PgConnection) {
    sql_query(include_str!("insert.sql")).execute(conn).unwrap();
}
