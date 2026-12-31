<?php
// Apuntar un entrenamiento.
require_once "funciones.php";

comprobar_rol("cliente");

// Ejercicios para el desplegable.
$ejercicios = $conexion->query("SELECT * FROM ejercicios ORDER BY nombre")->fetchAll(PDO::FETCH_ASSOC);
$ids = [];
foreach ($ejercicios as $ejercicio) {
    $ids[] = $ejercicio["id"];
}

$error = "";
$fecha = date("Y-m-d");

if ($_SERVER["REQUEST_METHOD"] == "POST") {
    $fecha = $_POST["fecha"];
    $notas = trim($_POST["notas"]);

    if ($fecha == "" || $fecha > date("Y-m-d")) {
        $error = "La fecha no puede ser futura.";
    } else {
        // Guarda el entrenamiento.
        $consulta = $conexion->prepare("INSERT INTO entrenamientos (cliente_id, fecha, notas) VALUES (?, ?, ?)");
        $consulta->execute([$_SESSION["id"], $fecha, $notas]);
        $entrenamiento_id = $conexion->lastInsertId();

        // Guarda una fila por ejercicio.
        $consulta = $conexion->prepare(
            "INSERT INTO series (entrenamiento_id, ejercicio_id, series, repeticiones, peso) VALUES (?, ?, ?, ?, ?)"
        );
        $guardados = 0;
        for ($i = 0; $i < count($_POST["ejercicio"]); $i++) {
            $ejercicio_id = (int) $_POST["ejercicio"][$i];
            $n_series = (int) $_POST["series"][$i];
            $n_reps = (int) $_POST["repeticiones"][$i];
            $peso = (float) str_replace(",", ".", $_POST["peso"][$i]);

            // Ignora filas vacias o con datos invalidos.
            if (!in_array($ejercicio_id, $ids) || $n_series < 1 || $n_reps < 1 || $peso < 0) {
                continue;
            }

            $consulta->execute([$entrenamiento_id, $ejercicio_id, $n_series, $n_reps, $peso]);
            $guardados++;
        }

        if ($guardados == 0) {
            // Si no hay ejercicios, borra el entrenamiento.
            $conexion->prepare("DELETE FROM entrenamientos WHERE id = ?")->execute([$entrenamiento_id]);
            $error = "Anade al menos un ejercicio con sus series, repeticiones y kilos.";
        } else {
            $_SESSION["mensaje"] = "Entrenamiento guardado.";
            header("Location: cliente_historico.php");
            exit;
        }
    }
}

$titulo = "Apuntar entrenamiento";
include "cabecera.php";
?>

<h1>Apuntar entrenamiento</h1>

<?php if ($error != "") { ?>
    <p class="mensaje error"><?php echo escapar($error); ?></p>
<?php } ?>

<form method="post" class="tarjeta">
    <label for="fecha">Fecha</label>
    <input type="date" id="fecha" name="fecha" value="<?php echo escapar($fecha); ?>" max="<?php echo date("Y-m-d"); ?>" required>

    <h2>Ejercicios</h2>

    <div id="filas">
        <div class="fila">
            <select name="ejercicio[]" required>
                <option value="">Elegir ejercicio...</option>
                <?php foreach ($ejercicios as $ejercicio) { ?>
                    <option value="<?php echo $ejercicio["id"]; ?>">
                        <?php echo escapar($ejercicio["nombre"]) . " (" . escapar($ejercicio["grupo_muscular"]) . ")"; ?>
                    </option>
                <?php } ?>
            </select>
            <input type="number" name="series[]" min="1" value="3" required title="Series">
            <input type="number" name="repeticiones[]" min="1" value="10" required title="Repeticiones">
            <input type="number" name="peso[]" min="0" step="0.5" value="0" required title="Kilos">
            <button type="button" class="boton peligro pequeno quitar-fila">X</button>
        </div>
    </div>

    <p><button type="button" class="boton secundario" id="anadir-fila">+ Anadir ejercicio</button></p>

    <label for="notas">Notas (opcional)</label>
    <textarea id="notas" name="notas" rows="2"></textarea>

    <button type="submit" class="boton">Guardar entrenamiento</button>
</form>

<?php include "pie.php"; ?>
