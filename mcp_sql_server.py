from mcp.server.fastmcp import FastMCP
import pyodbc

mcp = FastMCP("SP100 SQL Server")

CONN_STR = (
    "DRIVER={ODBC Driver 17 for SQL Server};"
    "SERVER=10.0.0.52;"
    "DATABASE=SP100;"
    "UID=sa;"
    "PWD=Sylvamcl1;"
    "TrustServerCertificate=yes;"
)


def get_connection():
    return pyodbc.connect(CONN_STR)


@mcp.tool()
def query_sql(sql: str) -> str:
    """Execute a read-only SQL SELECT query against the SP100 database and return results."""
    if not sql.strip().upper().startswith("SELECT"):
        return "Error: Only SELECT queries are allowed via this tool."
    conn = get_connection()
    cursor = conn.cursor()
    cursor.execute(sql)
    columns = [desc[0] for desc in cursor.description]
    rows = cursor.fetchall()
    conn.close()
    if not rows:
        return "No rows returned."
    header = "\t".join(columns)
    body = "\n".join("\t".join(str(v) if v is not None else "NULL" for v in row) for row in rows)
    return f"{header}\n{body}"


@mcp.tool()
def execute_sql(sql: str) -> str:
    """Execute a non-SELECT SQL statement (UPDATE, INSERT, DELETE, etc.) against the SP100 database."""
    conn = get_connection()
    cursor = conn.cursor()
    cursor.execute(sql)
    rows_affected = cursor.rowcount
    conn.commit()
    conn.close()
    return f"Success. Rows affected: {rows_affected}"


@mcp.tool()
def list_tables() -> str:
    """List all user tables in the SP100 database."""
    conn = get_connection()
    cursor = conn.cursor()
    cursor.execute("""
        SELECT TABLE_NAME
        FROM INFORMATION_SCHEMA.TABLES
        WHERE TABLE_TYPE = 'BASE TABLE'
        ORDER BY TABLE_NAME
    """)
    tables = [row[0] for row in cursor.fetchall()]
    conn.close()
    return "\n".join(tables)


@mcp.tool()
def describe_table(table_name: str) -> str:
    """Show column names and data types for a given table."""
    conn = get_connection()
    cursor = conn.cursor()
    cursor.execute("""
        SELECT COLUMN_NAME, DATA_TYPE, CHARACTER_MAXIMUM_LENGTH, IS_NULLABLE
        FROM INFORMATION_SCHEMA.COLUMNS
        WHERE TABLE_NAME = ?
        ORDER BY ORDINAL_POSITION
    """, table_name)
    rows = cursor.fetchall()
    conn.close()
    if not rows:
        return f"Table '{table_name}' not found."
    return "\n".join(f"{r[0]} | {r[1]}({r[2] or ''}) | nullable={r[3]}" for r in rows)


if __name__ == "__main__":
    mcp.run()
