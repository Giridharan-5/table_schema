
import re
import mysql.connector
from pathlib import Path



# ==========================
# MYSQL CONFIGURATION
# ==========================
DB_CONFIG = {
    "host": "localhost",
    "user": "root",
    "password": "Giri@1848",
    "database": "cpcm"
}

DOCX_FILE = Path(__file__).parent / "table_schema.docx"


def extract_create_table_statements(file_path):
    with open(file_path, "r", encoding="utf-8") as f:
        content = f.read()

    pattern = re.compile(
        r"CREATE\s+TABLE\s+(?:IF\s+NOT\s+EXISTS\s+)?"
        r"`?[\w]+`?\s*\(.*?\)\s*"
        r"(?:ENGINE\s*=.*?;|;)",
        re.IGNORECASE | re.DOTALL
    )

    statements = pattern.findall(content)

    processed = []

    for statement in statements:
        statement = statement.strip()

        statement = re.sub(
            r"CREATE\s+TABLE\s+",
            "CREATE TABLE IF NOT EXISTS ",
            statement,
            count=1,
            flags=re.IGNORECASE
        )

        processed.append(statement)

    return processed


def create_tables():
    connection = None
    cursor = None

    try:
        connection = mysql.connector.connect(**DB_CONFIG)
        cursor = connection.cursor()

        statements = extract_create_table_statements(DOCX_FILE)

        if not statements:
            print("No CREATE TABLE statements found in the DOCX.")
            return

        print(f"Found {len(statements)} table definitions.\n")

        for index, statement in enumerate(statements, start=1):

            match = re.search(
                r"CREATE\s+TABLE\s+IF\s+NOT\s+EXISTS\s+`?(\w+)`?",
                statement,
                re.IGNORECASE
            )

            table_name = match.group(1) if match else f"Table_{index}"

            try:
                cursor.execute(statement)
                print(f"[OK] {table_name} - created or already exists")

            except mysql.connector.Error as e:
                print(f"[FAILED] {table_name} - {e}")

        connection.commit()
        print("\nTable creation process completed.")

    except mysql.connector.Error as e:
        print(f"Database connection error: {e}")

    except Exception as e:
        print(f"Unexpected error: {e}")

    finally:
        if cursor:
            cursor.close()

        if connection and connection.is_connected():
            connection.close()


if __name__ == "__main__":
    create_tables()
