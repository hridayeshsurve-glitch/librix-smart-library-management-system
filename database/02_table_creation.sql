USE librix_db;

CREATE TABLE IF NOT EXISTS categories (
  category_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  category_name VARCHAR(80) NOT NULL UNIQUE,
  description VARCHAR(255),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS authors (
  author_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  author_name VARCHAR(150) NOT NULL,
  biography TEXT,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_authors_name (author_name)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS books (
  book_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  isbn VARCHAR(20) UNIQUE,
  title VARCHAR(200) NOT NULL,
  category_id INT UNSIGNED,
  publisher VARCHAR(150),
  publication_year SMALLINT UNSIGNED,
  language VARCHAR(40) NOT NULL DEFAULT 'English',
  description TEXT,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_books_category FOREIGN KEY (category_id) REFERENCES categories(category_id)
    ON UPDATE CASCADE ON DELETE SET NULL,
  CONSTRAINT chk_books_year CHECK (publication_year IS NULL OR publication_year BETWEEN 1000 AND 2100),
  INDEX idx_books_title (title),
  INDEX idx_books_category (category_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS book_authors (
  book_id INT UNSIGNED NOT NULL,
  author_id INT UNSIGNED NOT NULL,
  author_order TINYINT UNSIGNED NOT NULL DEFAULT 1,
  PRIMARY KEY (book_id, author_id),
  CONSTRAINT fk_book_authors_book FOREIGN KEY (book_id) REFERENCES books(book_id) ON DELETE CASCADE,
  CONSTRAINT fk_book_authors_author FOREIGN KEY (author_id) REFERENCES authors(author_id) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS book_copies (
  copy_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  book_id INT UNSIGNED NOT NULL,
  accession_number VARCHAR(40) NOT NULL UNIQUE,
  shelf_location VARCHAR(40),
  copy_status ENUM('AVAILABLE','ISSUED','RESERVED','LOST','DAMAGED') NOT NULL DEFAULT 'AVAILABLE',
  acquired_on DATE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_copies_book FOREIGN KEY (book_id) REFERENCES books(book_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  INDEX idx_copies_book_status (book_id, copy_status)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS members (
  member_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  enrollment_no VARCHAR(40) NOT NULL UNIQUE,
  full_name VARCHAR(120) NOT NULL,
  email VARCHAR(190) NOT NULL UNIQUE,
  phone VARCHAR(25),
  department VARCHAR(100),
  member_type ENUM('STUDENT','FACULTY','STAFF','OTHER') NOT NULL DEFAULT 'STUDENT',
  member_status ENUM('ACTIVE','SUSPENDED','INACTIVE') NOT NULL DEFAULT 'ACTIVE',
  joined_on DATE NOT NULL DEFAULT (CURRENT_DATE),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_members_name (full_name)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS users (
  user_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  member_id INT UNSIGNED UNIQUE,
  username VARCHAR(60) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  role ENUM('ADMIN','LIBRARIAN','MEMBER') NOT NULL DEFAULT 'MEMBER',
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  last_login_at DATETIME,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_users_member FOREIGN KEY (member_id) REFERENCES members(member_id)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS loans (
  loan_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  copy_id INT UNSIGNED NOT NULL,
  member_id INT UNSIGNED NOT NULL,
  issued_by INT UNSIGNED,
  issue_date DATE NOT NULL DEFAULT (CURRENT_DATE),
  due_date DATE NOT NULL,
  loan_status ENUM('ACTIVE','RETURNED','LOST') NOT NULL DEFAULT 'ACTIVE',
  active_copy_id INT UNSIGNED GENERATED ALWAYS AS (CASE WHEN loan_status='ACTIVE' THEN copy_id ELSE NULL END) STORED,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_loans_copy FOREIGN KEY (copy_id) REFERENCES book_copies(copy_id) ON DELETE RESTRICT,
  CONSTRAINT fk_loans_member FOREIGN KEY (member_id) REFERENCES members(member_id) ON DELETE RESTRICT,
  CONSTRAINT fk_loans_user FOREIGN KEY (issued_by) REFERENCES users(user_id) ON DELETE SET NULL,
  CONSTRAINT chk_loan_dates CHECK (due_date >= issue_date),
  INDEX idx_loans_member_status (member_id, loan_status),
  INDEX idx_loans_due_status (due_date, loan_status),
  INDEX idx_loans_copy_status (copy_id, loan_status),
  UNIQUE KEY uq_one_active_loan_per_copy (active_copy_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS returns (
  return_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  loan_id BIGINT UNSIGNED NOT NULL UNIQUE,
  received_by INT UNSIGNED,
  return_date DATE NOT NULL DEFAULT (CURRENT_DATE),
  condition_on_return ENUM('GOOD','DAMAGED','LOST') NOT NULL DEFAULT 'GOOD',
  notes VARCHAR(500),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_returns_loan FOREIGN KEY (loan_id) REFERENCES loans(loan_id) ON DELETE RESTRICT,
  CONSTRAINT fk_returns_user FOREIGN KEY (received_by) REFERENCES users(user_id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS reservations (
  reservation_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  book_id INT UNSIGNED NOT NULL,
  member_id INT UNSIGNED NOT NULL,
  reservation_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  reservation_status ENUM('WAITING','FULFILLED','CANCELLED','EXPIRED') NOT NULL DEFAULT 'WAITING',
  fulfilled_copy_id INT UNSIGNED,
  expires_at DATETIME,
  CONSTRAINT fk_reservations_book FOREIGN KEY (book_id) REFERENCES books(book_id) ON DELETE RESTRICT,
  CONSTRAINT fk_reservations_member FOREIGN KEY (member_id) REFERENCES members(member_id) ON DELETE RESTRICT,
  CONSTRAINT fk_reservations_copy FOREIGN KEY (fulfilled_copy_id) REFERENCES book_copies(copy_id) ON DELETE SET NULL,
  INDEX idx_reservation_queue (book_id, reservation_status, reservation_date)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS fine_policies (
  policy_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  policy_name VARCHAR(100) NOT NULL,
  daily_rate DECIMAL(8,2) NOT NULL,
  effective_from DATE NOT NULL,
  effective_to DATE,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  CONSTRAINT chk_policy_rate CHECK (daily_rate >= 0),
  CONSTRAINT chk_policy_dates CHECK (effective_to IS NULL OR effective_to >= effective_from),
  INDEX idx_policy_active_dates (is_active, effective_from, effective_to)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS fines (
  fine_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  loan_id BIGINT UNSIGNED NOT NULL UNIQUE,
  policy_id INT UNSIGNED,
  overdue_days INT UNSIGNED NOT NULL DEFAULT 0,
  fine_amount DECIMAL(10,2) NOT NULL DEFAULT 0,
  fine_status ENUM('UNPAID','PARTIALLY_PAID','PAID','WAIVED') NOT NULL DEFAULT 'UNPAID',
  assessed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_fines_loan FOREIGN KEY (loan_id) REFERENCES loans(loan_id) ON DELETE RESTRICT,
  CONSTRAINT fk_fines_policy FOREIGN KEY (policy_id) REFERENCES fine_policies(policy_id) ON DELETE SET NULL,
  CONSTRAINT chk_fine_amount CHECK (fine_amount >= 0)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS fine_payments (
  payment_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  fine_id BIGINT UNSIGNED NOT NULL,
  received_by INT UNSIGNED,
  amount_paid DECIMAL(10,2) NOT NULL,
  payment_method ENUM('CASH','UPI','CARD','OTHER') NOT NULL DEFAULT 'CASH',
  reference_code VARCHAR(100),
  payment_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_payments_fine FOREIGN KEY (fine_id) REFERENCES fines(fine_id) ON DELETE RESTRICT,
  CONSTRAINT fk_payments_user FOREIGN KEY (received_by) REFERENCES users(user_id) ON DELETE SET NULL,
  CONSTRAINT chk_payment_amount CHECK (amount_paid > 0),
  INDEX idx_payments_date (payment_date)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS audit_logs (
  log_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id INT UNSIGNED,
  action_type VARCHAR(60) NOT NULL,
  entity_name VARCHAR(60) NOT NULL,
  entity_id VARCHAR(80),
  details JSON,
  ip_address VARCHAR(45),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_audit_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE SET NULL,
  INDEX idx_audit_created (created_at),
  INDEX idx_audit_entity (entity_name, entity_id)
) ENGINE=InnoDB;
