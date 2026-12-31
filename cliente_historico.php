<?php
// Historico del cliente.
require_once "funciones.php";

comprobar_rol("cliente");

// Entrenamientos del cliente.
$consulta = $conexion->prepare("SELECT * FROM entrenamientos WHERE cliente_id = ? ORDER BY fecha DESC, id DESC");
$consulta->execute([$_SESSION["id"]]);
$entrenamientos = $consulta->fetchAll(PDO::FETCH_ASSOC);

// Series de esos entrenamientos.
$consulta = $conexion->prepare(
    "SELECT s.entrenamiento_id, s.series, s.repeticiones, s.peso, e.nombre
     FROM series s
     JOIN ejercicios e ON e.id = s.ejercicio_id
     JOIN entrenamientos en ON en.id = s.entrenamiento_id
     WHERE en.cliente_id = ?
     ORDER BY s.id"
);
$consulta->execute([$_SESSION["id"]]);
$series = $consulta->fetchAll(PDO::FETCH_ASSOC);

// Agrupa las series por entrenamiento.
$series_por_entrenamiento = [];
foreach ($series as $serie) {
    $series_por_entrenamiento[$serie["entrenamiento_id"]][] = $serie;
}

$titulo = "Historico";
include "cabecera.php";
?>

<div class="cabecera-pagina">
    <h1>Historico de entrenamientos</h1>
    <a class="boton" href="cliente_apuntar.php">Apuntar entrenamiento</a>
</div>

<?php if (count($entrenamientos) == 0) { ?>
    <div class="tarjeta"><p class="tenue">Todavia no has apuntado ningun entrenamiento.</p></div>
<?php } ?>

<?php foreach ($entrenamientos as $entrenamiento) { ?>
    <div class="tarjeta">
        <h2><?php echo fecha_es($entrenamiento["fecha"]); ?></h2>

        <?php if ($entrenamiento["notas"] != "") { ?>
            <p class="tenue"><?php echo escapar($entrenamiento["notas"]); ?></p>
        <?php } ?>

        <table class="tabla">
            <tr>
                <th>Ejercicio</th>
                <th class="num">Series</th>
                <th class="num">Repeticiones</th>
                <th class="num">Peso (kg)</th>
            </tr>
            <?php foreach ($series_por_entrenamiento[$entrenamiento["id"]] ?? [] as $serie) { ?>
                <tr>
                    <td><?php echo escapar($serie["nombre"]); ?></td>
                    <td class="num"><?php echo $serie["series"]; ?></td>
                    <td class="num"><?php echo $serie["repeticiones"]; ?></td>
                    <td class="num"><?php echo $serie["peso"]; ?></td>
                </tr>
            <?php } ?>
        </table>
    </div>
<?php } ?>

<?php include "pie.php"; ?>
