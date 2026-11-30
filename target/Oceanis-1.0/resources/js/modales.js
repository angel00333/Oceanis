
/* ==========================================
   OCEANIS SYSTEM - MODALES GENERALES
   BARCO, MUELLE, CLIENTE, PUERTO,
   CARGA Y ATRAQUE
   ========================================== */

document.addEventListener("DOMContentLoaded", function () {

    // ======================================
    // FORMATEAR VALORES PARA INPUTS DE FECHA
    // ======================================

    function formatearFechaHora(valor) {

        if (!valor || valor === "null") {
            return "";
        }

        // Admite:
        // 2026-11-19T14:30:00
        // 2026-11-19 14:30:00
        // 2026-11-19T14:30

        return valor.trim()
                    .replace(" ", "T")
                    .substring(0, 16);
    }


    // ======================================
    // LIMPIAR MODALES DE REGISTRO
    // ======================================

    document.querySelectorAll(".ocean-modal-nuevo")
        .forEach(function (modal) {

            modal.addEventListener("show.bs.modal", function () {

                const formulario = modal.querySelector("form");

                if (formulario) {
                    formulario.reset();
                }

            });

        });


    // ======================================
    // CARGAR MODALES DE MODIFICACIÓN
    // ======================================

    document.querySelectorAll(".ocean-modal-editar")
        .forEach(function (modal) {

            modal.addEventListener("show.bs.modal", function (evento) {

                const boton = evento.relatedTarget;

                if (!boton) {
                    return;
                }

                const formulario = modal.querySelector("form");

                if (!formulario) {
                    return;
                }

                formulario.reset();

                // RECORRER CAMPOS

                formulario.querySelectorAll("[name]")
                    .forEach(function (campo) {

                        const nombre = campo.getAttribute("name");
                        const atributo = "data-" + nombre;

                        if (!boton.hasAttribute(atributo)) {
                            return;
                        }

                        const valor = boton.getAttribute(atributo);

                        // CHECKBOX

                        if (campo.type === "checkbox") {

                            campo.checked =
                                valor === "true" || valor === "1";

                        // RADIO

                        } else if (campo.type === "radio") {

                            campo.checked = campo.value === valor;

                        // FECHA Y HORA

                        } else if (campo.type === "datetime-local") {

                            campo.value = formatearFechaHora(valor);

                        // FECHA

                        } else if (campo.type === "date") {

                            campo.value = valor ? valor.substring(0, 10) : "";

                        // DEMÁS CAMPOS

                        } else {

                            campo.value = valor || "";

                        }

                    });

            });

        });


    // ======================================
    // CONFIRMAR ELIMINACIÓN
    // ======================================

    document.querySelectorAll(".ocean-form-eliminar")
        .forEach(function (formulario) {

            formulario.addEventListener("submit", function (evento) {

                const mensaje =
                    formulario.dataset.confirmacion ||
                    "¿Está seguro de eliminar este registro?";

                if (!window.confirm(mensaje)) {
                    evento.preventDefault();
                }

            });

        });


    // ======================================
    // VALIDAR FECHAS DE ATRAQUES
    // ======================================

    document.querySelectorAll(
        "#modalNuevoAtraque form, #modalEditarAtraque form"
    ).forEach(function (formulario) {

        formulario.addEventListener("submit", function (evento) {

            const llegada = formulario.querySelector(
                '[name="fecha_llegada"]'
            );

            const salida = formulario.querySelector(
                '[name="fecha_salida"]'
            );

            if (!llegada || !salida) {
                return;
            }

            if (llegada.value && salida.value) {

                if (salida.value < llegada.value) {

                    evento.preventDefault();

                    salida.setCustomValidity(
                        "La fecha de salida no puede ser anterior a la llegada."
                    );

                    salida.reportValidity();
                    return;
                }

            }

            salida.setCustomValidity("");

        });

        const llegada = formulario.querySelector(
            '[name="fecha_llegada"]'
        );

        const salida = formulario.querySelector(
            '[name="fecha_salida"]'
        );

        if (llegada && salida) {

            llegada.addEventListener("change", function () {
                salida.setCustomValidity("");
            });

            salida.addEventListener("change", function () {
                salida.setCustomValidity("");
            });

            salida.addEventListener("input", function () {
                salida.setCustomValidity("");
            });

        }

    });

});
