<?php
/**
 * AttParStudents - Liste complète des étudiants
 */
require_once 'db_connect.php';

$conn = getConnection();
$students = [];
$error = '';
$searchTerm = $_GET['search'] ?? '';
$filterGroup = $_GET['group'] ?? '';

if ($conn) {
    try {
        // Build query with filters
        $sql = "SELECT * FROM students WHERE 1=1";
        $params = [];
        
        if ($searchTerm) {
            $sql .= " AND (fullname LIKE ? OR matricule LIKE ? OR email LIKE ?)";
            $searchParam = "%$searchTerm%";
            $params[] = $searchParam;
            $params[] = $searchParam;
            $params[] = $searchParam;
        }
        
        if ($filterGroup) {
            $sql .= " AND group_id = ?";
            $params[] = $filterGroup;
        }
        
        $sql .= " ORDER BY group_id ASC, fullname ASC";
        
        $stmt = $conn->prepare($sql);
        $stmt->execute($params);
        $students = $stmt->fetchAll();
        
        // Get all groups for filter
        $groups = $conn->query("SELECT DISTINCT group_id FROM students ORDER BY group_id")->fetchAll();
        
    } catch (PDOException $e) {
        $error = "Erreur: " . $e->getMessage();
    }
}
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Liste des Étudiants - AttParStudents</title>
    <link rel="stylesheet" href="style.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        .filter-bar {
            background: var(--bg-card);
            padding: 20px;
            border-radius: 16px;
            margin-bottom: 30px;
            display: flex;
            gap: 15px;
            flex-wrap: wrap;
            align-items: center;
        }
        .filter-bar input, .filter-bar select {
            padding: 12px 16px;
            border: 2px solid var(--border);
            border-radius: 10px;
            background: var(--bg-darkest);
            color: white;
            font-size: 14px;
        }
        .filter-bar input {
            flex: 1;
            min-width: 250px;
        }
        .filter-bar select {
            min-width: 150px;
        }
        .stats-mini {
            display: flex;
            gap: 20px;
            margin-bottom: 25px;
            flex-wrap: wrap;
        }
        .stat-mini {
            background: var(--bg-card);
            padding: 15px 25px;
            border-radius: 12px;
            border-left: 4px solid var(--neon-cyan);
        }
        .stat-mini h4 {
            font-size: 28px;
            color: var(--neon-cyan);
            margin: 0;
        }
        .stat-mini p {
            margin: 5px 0 0 0;
            color: var(--text-light);
            font-size: 13px;
        }
        .group-badge {
            background: var(--gradient-main);
            color: white;
            padding: 6px 14px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 700;
            display: inline-block;
        }
    </style>
</head>
<body>

<header class="topbar">
  <div class="container-nav">
    <div class="brand">
      <div class="logo">👥</div>
      <h1>AttParStudents</h1>
    </div>

    <nav class="nav">
      <ul class="navbar">
        <li><a href="index.php">Dashboard</a></li>
        <li><a href="students.php">Students</a></li>
        <li><a href="sessions.php">Sessions</a></li>
        <li><a href="reports.php">Analytics</a></li>
        <li><a href="logout.php">Logout</a></li>
      </ul>
    </nav>
  </div>
</header>

<main style="padding:40px 30px; max-width:1400px; margin:0 auto;">

    <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:20px; flex-wrap:wrap; gap:15px;">
        <div>
            <h1 style="color:white; margin:0; font-size:32px;">📚 Liste des Étudiants</h1>
            <p style="color:var(--text-light); margin:8px 0 0 0;">Base de données complète des étudiants inscrits</p>
        </div>
        <a href="students.php" class="hero-btn" style="padding:12px 24px; font-size:14px;">+ Ajouter un étudiant</a>
    </div>

    <?php if ($error): ?>
        <div class="message error"><?= htmlspecialchars($error) ?></div>
    <?php endif; ?>

    <!-- Mini Statistics -->
    <div class="stats-mini">
        <div class="stat-mini">
            <h4><?= count($students) ?></h4>
            <p>Étudiants affichés</p>
        </div>
        <div class="stat-mini">
            <h4><?= $conn ? $conn->query("SELECT COUNT(*) FROM students")->fetchColumn() : 0 ?></h4>
            <p>Total inscrits</p>
        </div>
        <div class="stat-mini">
            <h4><?= $conn ? $conn->query("SELECT COUNT(DISTINCT group_id) FROM students")->fetchColumn() : 0 ?></h4>
            <p>Groupes</p>
        </div>
    </div>

    <!-- Search and Filter Bar -->
    <form method="GET" class="filter-bar">
        <input type="text" name="search" placeholder="🔍 Rechercher par nom, matricule ou email..." 
               value="<?= htmlspecialchars($searchTerm) ?>">
        
        <select name="group" onchange="this.form.submit()">
            <option value="">Tous les groupes</option>
            <?php foreach ($groups ?? [] as $g): ?>
                <option value="<?= htmlspecialchars($g['group_id']) ?>" 
                        <?= $filterGroup === $g['group_id'] ? 'selected' : '' ?>>
                    <?= htmlspecialchars($g['group_id']) ?>
                </option>
            <?php endforeach; ?>
        </select>
        
        <button type="submit" class="btn" style="padding:12px 24px;">Filtrer</button>
        
        <?php if ($searchTerm || $filterGroup): ?>
            <a href="list_students.php" class="btn outline" style="padding:12px 24px;">Réinitialiser</a>
        <?php endif; ?>
    </form>

    <!-- Students Table -->
    <div class="card">
        <?php if (empty($students)): ?>
            <div class="empty">
                <p>😔 Aucun étudiant trouvé</p>
                <p>Essayez de modifier vos critères de recherche</p>
            </div>
        <?php else: ?>
            <div style="overflow-x:auto;">
                <table class="table">
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Nom Complet</th>
                            <th>Matricule</th>
                            <th>Groupe</th>
                            <th>Email</th>
                            <th>Téléphone</th>
                            <th>Date d'inscription</th>
                            <th>Statut</th>
                        </tr>
                    </thead>
                    <tbody>
                        <?php foreach ($students as $student): ?>
                            <tr>
                                <td><strong><?= $student['id'] ?></strong></td>
                                <td>
                                    <strong style="color:white;"><?= htmlspecialchars($student['fullname']) ?></strong>
                                </td>
                                <td><code style="background:var(--bg-darkest); padding:4px 8px; border-radius:6px;"><?= htmlspecialchars($student['matricule']) ?></code></td>
                                <td><span class="group-badge"><?= htmlspecialchars($student['group_id']) ?></span></td>
                                <td style="color:var(--neon-cyan);"><?= htmlspecialchars($student['email']) ?></td>
                                <td><?= htmlspecialchars($student['phone'] ?? 'N/A') ?></td>
                                <td><?= date('d/m/Y', strtotime($student['enrollment_date'])) ?></td>
                                <td>
                                    <?php if ($student['is_active']): ?>
                                        <span class="status-badge status-open">✓ Actif</span>
                                    <?php else: ?>
                                        <span class="status-badge status-closed">✗ Inactif</span>
                                    <?php endif; ?>
                                </td>
                            </tr>
                        <?php endforeach; ?>
                    </tbody>
                </table>
            </div>
        <?php endif; ?>
    </div>

</main>

<footer class="footer">
    <p>AttParStudents Management System © <?= date('Y') ?></p>
</footer>

</body>
</html>