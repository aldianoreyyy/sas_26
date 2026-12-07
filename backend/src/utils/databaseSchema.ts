import { RowDataPacket } from 'mysql2';
import pool from '../config/database';

type TableName =
  | 'users'
  | 'categories'
  | 'equipment'
  | 'rentals'
  | 'rental_details'
  | 'payments'
  | 'returns';

const columnCache = new Map<TableName, Set<string>>();

export const getTableColumns = async (
  table: TableName
): Promise<Set<string>> => {
  const cachedColumns = columnCache.get(table);
  if (cachedColumns) {
    return cachedColumns;
  }

  const [rows] = await pool.query<RowDataPacket[]>(
    `SHOW COLUMNS FROM \`${table}\``
  );
  const columns = new Set(rows.map((row) => String(row.Field)));
  columnCache.set(table, columns);
  return columns;
};
