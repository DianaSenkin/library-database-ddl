DROP TABLE IF EXISTS Reviews CASCADE;
DROP TABLE IF EXISTS Reservations CASCADE;
DROP TABLE IF EXISTS Borrowings CASCADE;
DROP TABLE IF EXISTS BookCopies CASCADE;
DROP TABLE IF EXISTS BookAuthors CASCADE;
DROP TABLE IF EXISTS Books CASCADE;
DROP TABLE IF EXISTS Authors CASCADE;
DROP TABLE IF EXISTS Categories CASCADE;
DROP TABLE IF EXISTS Members CASCADE;

CREATE TABLE Members (
    member_id SERIAL,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL,
    phone VARCHAR(20),
    registration_date DATE NOT NULL DEFAULT CURRENT_DATE,

    CONSTRAINT pk_members PRIMARY KEY (member_id),
    CONSTRAINT uq_members_email UNIQUE (email),
    CONSTRAINT chk_members_email_format CHECK (email LIKE '%@%.%')
);

CREATE TABLE Categories (
    category_id SERIAL,
    name VARCHAR(50) NOT NULL,

    CONSTRAINT pk_categories PRIMARY KEY (category_id),
    CONSTRAINT uq_categories_name UNIQUE (name)
);

CREATE TABLE Authors (
    author_id SERIAL,
    full_name VARCHAR(100) NOT NULL,

    CONSTRAINT pk_authors PRIMARY KEY (author_id)
);

CREATE TABLE Books (
    book_id SERIAL,
    title VARCHAR(200) NOT NULL,
    isbn VARCHAR(20) NOT NULL,
    publication_year INT,
    category_id INT,

    CONSTRAINT pk_books PRIMARY KEY (book_id),
    CONSTRAINT uq_books_isbn UNIQUE (isbn),
    CONSTRAINT fk_books_category FOREIGN KEY (category_id)
        REFERENCES Categories(category_id) ON DELETE SET NULL,
    CONSTRAINT chk_books_pub_year CHECK (publication_year > 0 AND publication_year <= EXTRACT(YEAR FROM CURRENT_DATE))
);

CREATE TABLE BookAuthors (
    book_id INT NOT NULL,
    author_id INT NOT NULL,

    CONSTRAINT pk_book_authors PRIMARY KEY (book_id, author_id),
    CONSTRAINT fk_book_authors_book FOREIGN KEY (book_id)
        REFERENCES Books(book_id) ON DELETE CASCADE,
    CONSTRAINT fk_book_authors_author FOREIGN KEY (author_id)
        REFERENCES Authors(author_id) ON DELETE CASCADE
);

CREATE TABLE BookCopies (
    copy_id SERIAL,
    book_id INT NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'available',

    CONSTRAINT pk_book_copies PRIMARY KEY (copy_id),
    CONSTRAINT fk_book_copies_book FOREIGN KEY (book_id)
        REFERENCES Books(book_id) ON DELETE CASCADE,
    CONSTRAINT chk_book_copies_status CHECK (
        status IN ('available', 'borrowed', 'reserved', 'damaged', 'lost')
    )
);

CREATE TABLE Borrowings (
    borrowing_id SERIAL,
    copy_id INT NOT NULL,
    member_id INT NOT NULL,
    borrowing_date DATE NOT NULL DEFAULT CURRENT_DATE,
    due_date DATE NOT NULL,
    return_date DATE NULL,

    CONSTRAINT pk_borrowings PRIMARY KEY (borrowing_id),
    CONSTRAINT fk_borrowings_copy FOREIGN KEY (copy_id)
        REFERENCES BookCopies(copy_id) ON DELETE RESTRICT,
    CONSTRAINT fk_borrowings_member FOREIGN KEY (member_id)
        REFERENCES Members(member_id) ON DELETE RESTRICT,
    CONSTRAINT chk_borrowings_dates CHECK (
        due_date >= borrowing_date AND (return_date IS NULL OR return_date >= borrowing_date)
    )
);

CREATE TABLE Reservations (
    reservation_id SERIAL,
    book_id INT NOT NULL,
    member_id INT NOT NULL,
    reservation_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) NOT NULL DEFAULT 'pending',

    CONSTRAINT pk_reservations PRIMARY KEY (reservation_id),
    CONSTRAINT fk_reservations_book FOREIGN KEY (book_id)
        REFERENCES Books(book_id) ON DELETE CASCADE,
    CONSTRAINT fk_reservations_member FOREIGN KEY (member_id)
        REFERENCES Members(member_id) ON DELETE CASCADE,
    CONSTRAINT chk_reservations_status CHECK (
        status IN ('pending', 'fulfilled', 'cancelled', 'expired')
    )
);

CREATE TABLE Reviews (
    review_id SERIAL,
    book_id INT NOT NULL,
    member_id INT NOT NULL,
    rating INT NOT NULL,
    review_text TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_reviews PRIMARY KEY (review_id),
    CONSTRAINT fk_reviews_book FOREIGN KEY (book_id)
        REFERENCES Books(book_id) ON DELETE CASCADE,
    CONSTRAINT fk_reviews_member FOREIGN KEY (member_id)
        REFERENCES Members(member_id) ON DELETE CASCADE,
    CONSTRAINT uq_reviews_book_member UNIQUE (book_id, member_id),
    CONSTRAINT chk_reviews_rating CHECK (rating BETWEEN 1 AND 5)
);

CREATE INDEX idx_books_category_id ON Books(category_id);
CREATE INDEX idx_book_copies_book_id ON BookCopies(book_id);
CREATE INDEX idx_borrowings_copy_id ON Borrowings(copy_id);
CREATE INDEX idx_borrowings_member_id ON Borrowings(member_id);
CREATE INDEX idx_reservations_book_id ON Reservations(book_id);
CREATE INDEX idx_reservations_member_id ON Reservations(member_id);
CREATE INDEX idx_reviews_book_id ON Reviews(book_id);
CREATE INDEX idx_reviews_member_id ON Reviews(member_id);

CREATE INDEX idx_books_title ON Books(title);
CREATE INDEX idx_authors_full_name ON Authors(full_name);
CREATE INDEX idx_book_copies_status ON BookCopies(status);
CREATE INDEX idx_borrowings_active ON Borrowings(return_date) WHERE return_date IS NULL;