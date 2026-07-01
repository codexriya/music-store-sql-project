-- =====================================================
-- Music Store SQL Project
-- Author: Riya Singh
-- Database: Music Store (PostgreSQL)
-- =====================================================


-- =====================================================
-- Question 1: Rock Music Listeners
-- =====================================================

SELECT DISTINCT
    email,
    first_name,
    last_name
FROM customer
JOIN invoice
    ON customer.customer_id = invoice.customer_id
JOIN invoice_line
    ON invoice.invoice_id = invoice_line.invoice_id
WHERE track_id IN (
    SELECT track_id
    FROM track
    JOIN genre
        ON track.genre_id = genre.genre_id
    WHERE genre.name = 'Rock'
)
ORDER BY email;



-- =====================================================
-- Question 2: Top 10 Rock Artists
-- =====================================================

SELECT
    artist.artist_id,
    artist.name,
    COUNT(track.track_id) AS number_of_songs
FROM track
JOIN album
    ON album.album_id = track.album_id
JOIN artist
    ON artist.artist_id = album.artist_id
JOIN genre
    ON genre.genre_id = track.genre_id
WHERE genre.name = 'Rock'
GROUP BY artist.artist_id, artist.name
ORDER BY number_of_songs DESC
LIMIT 10;



-- =====================================================
-- Question 3: Tracks Longer Than Average
-- =====================================================

SELECT
    name,
    milliseconds
FROM track
WHERE milliseconds >
(
    SELECT AVG(milliseconds)
    FROM track
)
ORDER BY milliseconds DESC;



-- =====================================================
-- Question 4: Customer Spending on Best Selling Artist
-- =====================================================

WITH best_selling_artist AS
(
    SELECT
        ar.artist_id,
        ar.name AS artist_name,
        SUM(il.unit_price * il.quantity) AS total_sales
    FROM invoice_line il
    JOIN track t
        ON t.track_id = il.track_id
    JOIN album alb
        ON alb.album_id = t.album_id
    JOIN artist ar
        ON ar.artist_id = alb.artist_id
    GROUP BY ar.artist_id, ar.name
    ORDER BY total_sales DESC
    LIMIT 1
)

SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    bsa.artist_name,
    SUM(il.unit_price * il.quantity) AS amount_spent
FROM customer c
JOIN invoice i
    ON c.customer_id = i.customer_id
JOIN invoice_line il
    ON il.invoice_id = i.invoice_id
JOIN track t
    ON t.track_id = il.track_id
JOIN album alb
    ON alb.album_id = t.album_id
JOIN best_selling_artist bsa
    ON bsa.artist_id = alb.artist_id
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name,
    bsa.artist_name
ORDER BY amount_spent DESC;



-- =====================================================
-- Question 5: Most Popular Genre by Country
-- =====================================================

WITH popular_genre AS
(
    SELECT
        COUNT(invoice_line.quantity) AS purchases,
        customer.country,
        genre.name,
        genre.genre_id,
        ROW_NUMBER() OVER
        (
            PARTITION BY customer.country
            ORDER BY COUNT(invoice_line.quantity) DESC
        ) AS rowNo
    FROM invoice_line
    JOIN invoice
        ON invoice.invoice_id = invoice_line.invoice_id
    JOIN customer
        ON customer.customer_id = invoice.customer_id
    JOIN track
        ON track.track_id = invoice_line.track_id
    JOIN genre
        ON genre.genre_id = track.genre_id
    GROUP BY
        customer.country,
        genre.name,
        genre.genre_id
)

SELECT *
FROM popular_genre
WHERE rowNo = 1;