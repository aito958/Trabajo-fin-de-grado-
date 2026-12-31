<?php
// Cabecera comun. $titulo se define antes de incluirla.
?>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title><?php echo escapar($titulo); ?> - GimnasioApp</title>
    <link rel="stylesheet" href="css/estilos.css">
</head>
<body>

<header class="cabecera">
    <a class="logo" href="index.php">Gimnasio<span>App</span></a>

    <?php if (isset($_SESSION["id"])) { ?>
        <nav>
            <?php if ($_SESSION["rol"] == "cliente") { ?>
                <a href="cliente_panel.php">Inicio</a>
                <a href="cliente_rutina.php">Mi rutina</a>
                <a href="cliente_apuntar.php">Apuntar</a>
                <a href="cliente_historico.php">Historico</a>
                <a href="cliente_progreso.php">Progreso</a>
            <?php } else { ?>
                <a href="entrenador_panel.php">Inicio</a>
                <a href="entrenador_clientes.php">Clientes</a>
                <a href="entrenador_rutinas.php">Rutinas</a>
                <a href="entrenador_ejercicios.php">Ejercicios</a>
            <?php } ?>
        </nav>

        <div class="sesion">
            <span><?php echo escapar($_SESSION["nombre"]); ?> (<?php echo $_SESSION["rol"]; ?>)</span>
            <a class="boton pequeno" href="logout.php">Salir</a>
        </div>
    <?php } ?>
</header>

<main class="contenido">
<?php
// Muestra el mensaje guardado en la sesion.
if (isset($_SESSION["mensaje"])) {
    echo "<p class='mensaje'>" . escapar($_SESSION["mensaje"]) . "</p>";
    unset($_SESSION["mensaje"]);
}
?>
