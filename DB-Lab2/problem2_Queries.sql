USE library;

-- F2.1
SELECT title,
       price,
       (SELECT ROUND(AVG(price), 2) FROM BOOK) AS avg_library_price
FROM book_details
WHERE price > (SELECT AVG(price) FROM BOOK)
ORDER BY price DESC;

-- F2.2
SELECT b.book_id, b.title, b.price
FROM BOOK b
WHERE NOT EXISTS (
    SELECT 1 FROM LOAN l WHERE l.book_id = b.book_id
);

SELECT m.member_id, m.name, m.email
FROM MEMBER m
WHERE NOT EXISTS (
    SELECT 1 FROM LOAN l WHERE l.member_id = m.member_id
);

-- F2.3
SELECT bd.category_name, bd.title, bd.price
FROM book_details bd
WHERE bd.category_id IS NOT NULL
  AND bd.price = (
      SELECT MAX(b2.price)
      FROM BOOK b2
      WHERE b2.category_id = bd.category_id
  );

SELECT bd.title, bd.price, bd.category_name
FROM book_details bd
WHERE bd.category_id IS NOT NULL
  AND bd.price > (
      SELECT AVG(b2.price)
      FROM BOOK b2
      WHERE b2.category_id = bd.category_id
  );

-- F2.4
SELECT ROUND(AVG(loan_cnt), 2) AS avg_loans
FROM (
    SELECT m.member_id, COUNT(l.loan_id) AS loan_cnt
    FROM MEMBER m
    LEFT JOIN LOAN l ON m.member_id = l.member_id
    GROUP BY m.member_id
) member_counts;

SELECT m.member_id, m.name, COUNT(l.loan_id) AS total_loans
FROM MEMBER m
LEFT JOIN LOAN l ON m.member_id = l.member_id
GROUP BY m.member_id, m.name
HAVING COUNT(l.loan_id) > (
    SELECT AVG(loan_cnt)
    FROM (
        SELECT COUNT(l2.loan_id) AS loan_cnt
        FROM MEMBER m2
        LEFT JOIN LOAN l2 ON m2.member_id = l2.member_id
        GROUP BY m2.member_id
    ) mc
);

SELECT a.author_id, a.name
FROM AUTHOR a
WHERE EXISTS (
    SELECT 1
    FROM BOOK b
    JOIN LOAN l ON b.book_id = l.book_id
    WHERE b.author_id = a.author_id
);

-- F2.5
SELECT b.book_id,
       b.title,
       COUNT(r.review_id) AS review_count,
       COALESCE(ROUND(AVG(r.rating), 2), 0) AS avg_rating,
       CASE
           WHEN COUNT(r.review_id) = 0 THEN 'No review'
           WHEN AVG(r.rating) >= 4.5 THEN 'Excellent'
           WHEN AVG(r.rating) >= 3.5 THEN 'Good'
           ELSE 'Fair'
       END AS rating_label
FROM BOOK b
LEFT JOIN REVIEW r ON b.book_id = r.book_id
GROUP BY b.book_id, b.title;

SELECT b.book_id,
       b.title,
       ROUND(AVG(r.rating), 2) AS book_avg_rating
FROM BOOK b
JOIN REVIEW r ON b.book_id = r.book_id
GROUP BY b.book_id, b.title
HAVING AVG(r.rating) > (SELECT AVG(rating) FROM REVIEW);

-- F2.6
SELECT country FROM AUTHOR WHERE country IS NOT NULL
UNION
SELECT country FROM PUBLISHER WHERE country IS NOT NULL;

SELECT country FROM AUTHOR WHERE country IS NOT NULL
INTERSECT
SELECT country FROM PUBLISHER WHERE country IS NOT NULL;

SELECT country FROM AUTHOR WHERE country IS NOT NULL
EXCEPT
SELECT country FROM PUBLISHER WHERE country IS NOT NULL;

SELECT name, 'Author' AS type FROM AUTHOR
UNION ALL
SELECT name, 'Member' AS type FROM MEMBER
ORDER BY name ASC;