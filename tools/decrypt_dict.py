"""
工具脚本：将 Android SQLCipher 加密的 simple_dict.db 转换为明文 SQLite 数据库

用法：
  1. 安装依赖：pip install sqlcipher3
  2. 将 simple_dict.zip 解压得到 simple_dict.db
  3. 运行：python decrypt_dict.py simple_dict.db simple_dict_plain.db
  4. 将生成的 simple_dict_plain.db 放到 HarmonyOS 项目的
     entry/src/main/resources/rawfile/ 目录下

注意：
  - 密码硬编码为 "easyenglish"（与 Android 项目一致）
  - 生成的明文 DB 包含表 dict(origin TEXT PRIMARY KEY, translation TEXT)
"""

import sqlite3
import sys
import os

PASSWORD = "easyenglish"


def decrypt_db(src_path: str, dst_path: str) -> None:
    """解密 SQLCipher 加密的数据库并写入明文版本"""
    if not os.path.exists(src_path):
        print(f"Error: 源文件不存在: {src_path}")
        sys.exit(1)

    # 连接加密数据库
    conn = sqlite3.connect(src_path)
    cursor = conn.cursor()

    # SQLCipher 解密 key
    cursor.execute(f"PRAGMA key = '{PASSWORD}'")
    cursor.execute("PRAGMA cipher_compatibility = 4")

    # 验证是否能读取
    try:
        cursor.execute("SELECT COUNT(*) FROM dict")
        count = cursor.fetchone()[0]
        print(f"加密数据库读取成功，共 {count} 条记录")
    except Exception as e:
        print(f"Error: 无法读取加密数据库: {e}")
        print("请确保已安装 pysqlcipher3: pip install pysqlcipher3")
        conn.close()
        sys.exit(1)

    # 创建明文目标数据库
    if os.path.exists(dst_path):
        os.remove(dst_path)

    dst_conn = sqlite3.connect(dst_path)
    dst_cursor = dst_conn.cursor()

    # 创建同结构表
    dst_cursor.execute("""
        CREATE TABLE IF NOT EXISTS dict (
            origin TEXT PRIMARY KEY,
            translation TEXT
        )
    """)

    # 分批导出，避免内存占用过大
    batch_size = 5000
    offset = 0
    total_exported = 0
    while True:
        cursor.execute(
            "SELECT origin, translation FROM dict LIMIT ? OFFSET ?",
            (batch_size, offset)
        )
        rows = cursor.fetchall()
        if not rows:
            break
        dst_cursor.executemany(
            "INSERT OR IGNORE INTO dict (origin, translation) VALUES (?, ?)",
            rows
        )
        total_exported += len(rows)
        offset += batch_size
        print(f"已导出 {total_exported} / {count} ...")

    dst_conn.commit()
    print(f"完成！共导出 {total_exported} 条记录到 {dst_path}")

    conn.close()
    dst_conn.close()


if __name__ == "__main__":
    if len(sys.argv) < 3:
        print("用法: python decrypt_dict.py <加密DB路径> <输出明文DB路径>")
        print("示例: python decrypt_dict.py simple_dict.db simple_dict_plain.db")
        sys.exit(1)

    src = sys.argv[1]
    dst = sys.argv[2]
    decrypt_db(src, dst)
