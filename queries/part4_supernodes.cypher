// ==========================================
// Частина 4 — Виявлення супервузлів
// ==========================================

// 1. Загальний топ-15 вузлів у всьому графі за загальною кількістю зв'язків (degree)
MATCH (n)
WITH n, labels(n) AS nodeLabels, COUNT { (n)--() } AS degree
RETURN nodeLabels,
       coalesce(n.title, n.name, 'User ' + toString(n.userId)) AS identifier,
       degree
ORDER BY degree DESC
LIMIT 15;

// 2. Окремий зріз за типами вузлів (Топ-5 супервузлів серед Movie, User та Genre)
MATCH (m:Movie)
RETURN 'Movie' AS type, m.movieId AS id, m.title AS name, COUNT { (m)--() } AS degree
ORDER BY degree DESC
LIMIT 5;

MATCH (u:User)
RETURN 'User' AS type, u.userId AS id, 'User ' + toString(u.userId) AS name, COUNT { (u)--() } AS degree
ORDER BY degree DESC
LIMIT 5;

MATCH (g:Genre)
RETURN 'Genre' AS type, g.name AS id, g.name AS name, COUNT { (g)<-[:HAS_GENRE]-() } AS degree
ORDER BY degree DESC
LIMIT 5;