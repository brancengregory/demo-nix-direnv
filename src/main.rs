use sqlx::postgres::PgPoolOptions;
use std::env;

#[tokio::main]
async fn main() -> Result<(), sqlx::Error> {
    // 1. Read the connection string provided by direnv / .env
    let database_url = env::var("DATABASE_URL").expect("DATABASE_URL must be set");

    println!("🔌 Attempting to connect to {}", database_url);

    // 2. Connect to the Nix-provided PostgreSQL database
    let pool = PgPoolOptions::new()
        .max_connections(5)
        .connect(&database_url)
        .await?;

    // 3. Run a simple query to prove it works
    let row: (i32,) = sqlx::query_as("SELECT 1 + 1")
        .fetch_one(&pool)
        .await?;

    println!("✅ Success! The database calculated 1 + 1 = {}", row.0);

    Ok(())
}
