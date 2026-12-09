// ==========================================
// Базові запити
// ==========================================

// Запит 1. Знайти всі фільми жанру «Thriller» із середнім рейтингом вище 4.0
MATCH (g:Genre {name: 'Thriller'})<-[:HAS_GENRE]-(m:Movie)<-[r:RATED]-(:User)
WITH m, avg(r.rating) AS avgRating, count(r) AS ratingCount
WHERE avgRating > 4.0
RETURN m.movieId AS movieId,
       m.title AS title,
       round(avgRating, 2) AS avgRating,
       ratingCount
ORDER BY avgRating DESC, ratingCount DESC;

// Запит 2. Знайти користувачів, які поставили оцінку 5 більш ніж 50 фільмам
MATCH (u:User)-[r:RATED]->(m:Movie)
WHERE r.rating = 5
WITH u, count(m) AS fiveStarMovies
WHERE fiveStarMovies > 50
RETURN u.userId AS userId,
       u.gender AS gender,
       u.age AS age,
       u.occupation AS occupation,
       fiveStarMovies
ORDER BY fiveStarMovies DESC;

// ==========================================
// Запити середнього рівня
// ==========================================

// Запит 3. Знайти фільми, які обидва користувачі (userId=1 і userId=2) оцінили високо (рейтинг >= 4)
MATCH (u1:User {userId: 1})-[r1:RATED]->(m:Movie)<-[r2:RATED]-(u2:User {userId: 2})
WHERE r1.rating >= 4 AND r2.rating >= 4
RETURN m.movieId AS movieId,
       m.title AS title,
       r1.rating AS user1Rating,
       r2.rating AS user2Rating,
       (r1.rating + r2.rating) / 2.0 AS pairAvgRating
ORDER BY pairAvgRating DESC, m.title ASC;

// Запит 4. Знайти жанри, чиї фільми стабільно отримують високі оцінки — середній рейтинг і кількість оцінок
MATCH (g:Genre)<-[:HAS_GENRE]-(m:Movie)<-[r:RATED]-(:User)
WITH g, count(DISTINCT m) AS moviesCount, count(r) AS ratingsCount, avg(r.rating) AS avgRating
RETURN g.name AS genre,
       moviesCount,
       ratingsCount,
       round(avgRating, 3) AS avgRating
ORDER BY avgRating DESC, ratingsCount DESC;

// ==========================================
// Складні запити
// ==========================================

// Запит 5. Рекомендація «користувачі зі схожими смаками також дивилися» (для userId = 1)
MATCH (target:User {userId: 1})-[r1:RATED]->(common:Movie)<-[r2:RATED]-(peer:User)
WHERE r1.rating >= 4 AND r2.rating >= 4 AND target <> peer
WITH target, peer, count(common) AS commonLikedMovies
WHERE commonLikedMovies >= 5
MATCH (peer)-[r3:RATED]->(rec:Movie)
WHERE r3.rating >= 4 AND NOT EXISTS {
    MATCH (target)-[:RATED]->(rec)
}
RETURN rec.movieId AS movieId,
       rec.title AS title,
       count(DISTINCT peer) AS recommendedByUsers,
       round(avg(r3.rating), 2) AS peerAvgRating
ORDER BY recommendedByUsers DESC, peerAvgRating DESC
LIMIT 10;

// Запит 6. Найкоротший ланцюжок зв’язку між двома користувачами через спільні фільми
MATCH (u1:User {userId: 1}), (u2:User {userId: 500})
MATCH path = shortestPath((u1)-[:RATED*]-(u2))
RETURN length(path) AS pathLength,
       [n IN nodes(path) | coalesce(n.title, 'User ' + toString(n.userId))] AS chain;