<%-- 
    Document   : VistaMuelle
    Created on : 17 nov 2026, 2:45:50 p.m.
    Author     : AB_Geo
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%
    // VALIDAR SESIÓN

    HttpSession sesion = request.getSession(false);

    if (sesion == null
            || sesion.getAttribute("sesion") == null
            || !(sesion.getAttribute("idusuario") instanceof Integer)) {

        response.sendRedirect(
                request.getContextPath() + "/login.jsp"
        );
        return;
    }

    // EVITAR CACHÉ DE PÁGINAS PROTEGIDAS

    response.setHeader(
            "Cache-Control",
            "no-store, no-cache, must-revalidate"
    );

    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);
%>
<!DOCTYPE html>
<html lang="es">

<head>
    <meta charset="UTF-8">
    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Muelles - Oceanis System</title>

    <link rel="stylesheet"
          href="resources/css/bootstrap.min.css">

    <link rel="stylesheet"
          href="resources/fontawesome/css/all.css">

    <link rel="stylesheet"
          href="resources/css/Oceanis_dark.css">
    <style>
        .ocean-buscador-relacion {
            position: relative;
        }
        /* El select original sigue enviando el ID al servlet, pero no ocupa espacio. */
        .ocean-select-relacion-original {
            display: none !important;
        }
        .ocean-buscador-relacion .ocean-buscar-en-select {
            display: block;
            width: 100%;
            padding-left: 43px !important;
            padding-right: 37px !important;
            text-overflow: ellipsis;
        }
        .ocean-buscador-relacion .ocean-buscador-icono,
        .ocean-buscador-relacion .ocean-buscador-flecha {
            position: absolute;
            top: 50%;
            transform: translateY(-50%);
            pointer-events: none;
            color: #9eabc2;
            z-index: 2;
            font-size: 14px;
            line-height: 1;
        }
        .ocean-buscador-relacion .ocean-buscador-icono { left: 15px; }
        .ocean-buscador-relacion .ocean-buscador-flecha { right: 13px; }
        .ocean-resultados-relacion {
            position: absolute;
            left: 0;
            right: 0;
            top: calc(100% + 4px);
            z-index: 1080;
            max-height: 220px;
            overflow-y: auto;
            border: 1px solid #596781;
            border-radius: 6px;
            background: #172038;
            color: #edf2ff;
            box-shadow: 0 8px 24px rgba(0,0,0,.4);
        }
        .ocean-resultados-relacion[hidden] { display: none !important; }
        .ocean-resultados-relacion button {
            display: block;
            width: 100%;
            padding: 10px 12px;
            border: 0;
            border-bottom: 1px solid #33415c;
            background: transparent;
            color: inherit;
            text-align: left;
            font-size: 13px;
            cursor: pointer;
        }
        .ocean-resultados-relacion button:hover,
        .ocean-resultados-relacion button:focus,
        .ocean-resultados-relacion button.ocean-opcion-activa {
            background: #365076;
            color: #fff;
            outline: none;
        }
        .ocean-resultados-relacion .ocean-resultados-aviso {
            padding: 10px 12px;
            color: #bbc8df;
            font-size: 12px;
        }
    </style>
</head>

<body class="ocean-dashboard-page">

    <!-- NAVBAR -->

    <jsp:include page="resources/components/navbar.jsp"/>

    <main class="container mt-4 mb-5">

        <!-- ENCABEZADO -->

        <div class="d-flex justify-content-between
                    align-items-center flex-wrap gap-3 mb-4">

            <div>

                <h2>Lista de muelles</h2>

                <p class="ocean-page-subtitle">
                    Administración de muelles y su disponibilidad.
                </p>

            </div>

            <!-- NUEVO MUELLE -->

            <button type="button"
                    class="btn btn-primary"
                    data-bs-toggle="modal"
                    data-bs-target="#modalNuevoMuelle">

                <i class="fa-solid fa-plus"></i>
                Nuevo muelle

            </button>

        </div>

        <!-- MENSAJES -->

        <c:if test="${not empty mensaje}">

            <div class="alert alert-success" role="alert">

                <i class="fa-solid fa-circle-check"></i>
                <c:out value="${mensaje}"/>

            </div>

        </c:if>

        <c:if test="${not empty error}">

            <div class="alert alert-danger" role="alert">

                <i class="fa-solid fa-circle-exclamation"></i>
                <c:out value="${error}"/>

            </div>

        </c:if>

        <!-- BUSCADOR -->

        <form action="muelle"
              method="get"
              class="ocean-search">

            <label for="buscarMuelle">
                BUSCAR MUELLE
            </label>

            <div class="input-group">

                <span class="input-group-text">
                    <i class="fa-solid fa-magnifying-glass"></i>
                </span>

                <input type="text"
                       id="buscarMuelle"
                       name="texto"
                       class="form-control"
                       placeholder="Nombre, puerto o estado..."
                       value="<c:out value='${param.texto}'/>">

                <button type="submit"
                        name="mostrar"
                        value="1"
                        class="btn btn-search">

                    Buscar

                </button>

                <a href="muelle?mostrar=1"
                   class="btn btn-secondary">

                    Mostrar todos

                </a>

            </div>

        </form>

        <!-- LISTADO -->

        <div class="ocean-listado mt-4">

            <div class="ocean-table-responsive">

                <table id="tablaMuelles"
                       class="ocean-table ocean-table-striped ocean-table-hover">

                    <thead>

                        <tr>
                            <th>ID</th>
                            <th>NOMBRE</th>
                            <th>PUERTO</th>
                            <th>ESTADO</th>
                            <th>ACCIONES</th>
                        </tr>

                    </thead>

                    <tbody>

                        <c:forEach var="m" items="${DatosMuelle}">

                            <tr>

                                <td>
                                    <c:out value="${m.id}"/>
                                </td>

                                <td>
                                    <c:out value="${m.nombre}"/>
                                </td>

                                <td>
                                    <i class="fa-solid fa-anchor"></i>
                                    <c:out value="${m.puerto.nombre}"/>
                                </td>

                                <td>

                                    <c:choose>

                                        <c:when test="${m.estado == 'Disponible'}">

                                            <span class="ocean-muelle-estado ocean-muelle-disponible">

                                                <i class="fa-solid fa-circle-check"></i>
                                                Disponible

                                            </span>

                                        </c:when>

                                        <c:when test="${m.estado == 'Ocupado'}">

                                            <span class="ocean-muelle-estado ocean-muelle-ocupado">

                                                <i class="fa-solid fa-ship"></i>
                                                Ocupado

                                            </span>

                                        </c:when>

                                        <c:when test="${m.estado == 'En Mantenimiento'}">

                                            <span class="ocean-muelle-estado ocean-muelle-mantenimiento">

                                                <i class="fa-solid fa-screwdriver-wrench"></i>
                                                En Mantenimiento

                                            </span>

                                        </c:when>

                                        <c:when test="${m.estado == 'Fuera de Servicio'}">

                                            <span class="ocean-muelle-estado ocean-muelle-fuera">

                                                <i class="fa-solid fa-ban"></i>
                                                Fuera de Servicio

                                            </span>

                                        </c:when>

                                        <c:otherwise>

                                            <span class="ocean-muelle-estado">
                                                <c:out value="${m.estado}"/>
                                            </span>

                                        </c:otherwise>

                                    </c:choose>

                                </td>

                                <td>

                                    <!-- MODIFICAR -->

                                    <button type="button"
                                            class="btn btn-success"
                                            title="Modificar muelle"
                                            data-bs-toggle="modal"
                                            data-bs-target="#modalEditarMuelle"
                                            data-id="<c:out value='${m.id}'/>"
                                            data-puerto="<c:out value='${m.puerto.id}'/>"
                                            data-nombre="<c:out value='${m.nombre}'/>"
                                            data-estado="<c:out value='${m.estado}'/>">

                                        <i class="fa-solid fa-pen-to-square"></i>

                                    </button>

                                    <!-- ELIMINAR -->

                                    <form action="muelle"
                                          method="post"
                                          class="d-inline ocean-form-eliminar"
                                          data-confirmacion="¿Está seguro de eliminar este muelle?">

                                        <input type="hidden"
                                               name="id"
                                               value="<c:out value='${m.id}'/>">

                                        <button type="submit"
                                                name="eliminar"
                                                value="1"
                                                class="btn btn-danger"
                                                title="Eliminar muelle">

                                            <i class="fa-solid fa-trash"></i>

                                        </button>

                                    </form>

                                </td>

                            </tr>

                        </c:forEach>

                    </tbody>

                </table>

            </div>

            <!-- PAGINACIÓN -->

            <jsp:include page="resources/components/pagination.jsp"/>

        </div>

        <c:if test="${empty DatosMuelle}">

            <p class="ocean-empty-message mt-3">
                No se encontraron muelles registrados.
            </p>

        </c:if>

    </main>

    <!-- =====================================
         MODAL: REGISTRAR MUELLE
         ===================================== -->

    <div class="modal fade ocean-modal-nuevo"
         id="modalNuevoMuelle"
         tabindex="-1"
         aria-labelledby="tituloNuevoMuelle"
         aria-hidden="true">

        <div class="modal-dialog modal-dialog-centered">

            <div class="modal-content ocean-modal">

                <div class="modal-header">

                    <h5 class="modal-title"
                        id="tituloNuevoMuelle">

                        <i class="fa-solid fa-anchor"></i>
                        Registrar muelle

                    </h5>

                    <button type="button"
                            class="btn-close btn-close-white"
                            data-bs-dismiss="modal"
                            aria-label="Cerrar"></button>

                </div>

                <form action="muelle" method="post">

                    <div class="modal-body">

                        <!-- PUERTO -->

                        <div class="mb-3">

                            <label for="buscadorNuevoPuertoMuelle"
                                   class="form-label">

                                Puerto

                            </label>

                            <div class="ocean-buscador-relacion">


                                <i class="fa-solid fa-magnifying-glass ocean-buscador-icono" aria-hidden="true"></i>


                                <input id="buscadorNuevoPuertoMuelle"


                                       type="text"


                                       class="form-control ocean-buscar-en-select"


                                       data-select-objetivo="nuevoPuertoMuelle"


                                       role="combobox"


                                       aria-autocomplete="list"


                                       aria-controls="resultadosNuevoPuertoMuelle"


                                       aria-haspopup="listbox"


                                       aria-expanded="false"


                                       autocomplete="off"


                                       placeholder="Buscar puerto por nombre..."


                                       required>


                                <i class="fa-solid fa-chevron-down ocean-buscador-flecha" aria-hidden="true"></i>


                                <div id="resultadosNuevoPuertoMuelle" class="ocean-resultados-relacion" role="listbox" hidden></div>


                            </div>



                            <select id="nuevoPuertoMuelle"
                                    name="puerto"
                                    class="form-select ocean-select-relacion-original"
                                    aria-hidden="true"
                                    tabindex="-1"
                                    hidden>

                                <option value="">
                                    Seleccione un puerto
                                </option>

                                <c:forEach var="p" items="${DatosPuerto}">

                                    <option value="<c:out value='${p.id}'/>">

                                        <c:out value="${p.nombre}"/>

                                    </option>

                                </c:forEach>

                            </select>

                        </div>

                        <!-- NOMBRE -->

                        <div class="mb-3">

                            <label for="nuevoNombreMuelle"
                                   class="form-label">

                                Nombre

                            </label>

                            <input type="text"
                                   id="nuevoNombreMuelle"
                                   name="nombre"
                                   class="form-control"
                                   placeholder="Nombre del muelle"
                                   maxlength="100"
                                   required>

                        </div>

                        <!-- ESTADO -->

                        <div class="mb-3">

                            <label for="nuevoEstadoMuelle"
                                   class="form-label">

                                Estado

                            </label>

                            <select id="nuevoEstadoMuelle"
                                    name="estado"
                                    class="form-select"
                                    required>

                                <option value="">
                                    Seleccione un estado
                                </option>

                                <option value="Disponible">
                                    Disponible
                                </option>

                                <option value="Ocupado">
                                    Ocupado
                                </option>

                                <option value="En Mantenimiento">
                                    En Mantenimiento
                                </option>

                                <option value="Fuera de Servicio">
                                    Fuera de Servicio
                                </option>

                            </select>

                        </div>

                    </div>

                    <div class="modal-footer">

                        <button type="button"
                                class="btn btn-secondary"
                                data-bs-dismiss="modal">

                            Cancelar

                        </button>

                        <button type="submit"
                                name="guardar"
                                value="1"
                                class="btn btn-primary">

                            <i class="fa-solid fa-floppy-disk"></i>
                            Guardar muelle

                        </button>

                    </div>

                </form>

            </div>

        </div>

    </div>

    <!-- =====================================
         MODAL: MODIFICAR MUELLE
         ===================================== -->

    <div class="modal fade ocean-modal-editar"
         id="modalEditarMuelle"
         tabindex="-1"
         aria-labelledby="tituloEditarMuelle"
         aria-hidden="true">

        <div class="modal-dialog modal-dialog-centered">

            <div class="modal-content ocean-modal">

                <div class="modal-header">

                    <h5 class="modal-title"
                        id="tituloEditarMuelle">

                        <i class="fa-solid fa-pen-to-square"></i>
                        Modificar muelle

                    </h5>

                    <button type="button"
                            class="btn-close btn-close-white"
                            data-bs-dismiss="modal"
                            aria-label="Cerrar"></button>

                </div>

                <form action="muelle" method="post">

                    <!-- ID DEL MUELLE -->

                    <input type="hidden"
                           name="id">

                    <div class="modal-body">

                        <!-- PUERTO -->

                        <div class="mb-3">

                            <label for="buscadorEditarPuertoMuelle"
                                   class="form-label">

                                Puerto

                            </label>

                            <div class="ocean-buscador-relacion">


                                <i class="fa-solid fa-magnifying-glass ocean-buscador-icono" aria-hidden="true"></i>


                                <input id="buscadorEditarPuertoMuelle"


                                       type="text"


                                       class="form-control ocean-buscar-en-select"


                                       data-select-objetivo="editarPuertoMuelle"


                                       role="combobox"


                                       aria-autocomplete="list"


                                       aria-controls="resultadosEditarPuertoMuelle"


                                       aria-haspopup="listbox"


                                       aria-expanded="false"


                                       autocomplete="off"


                                       placeholder="Buscar puerto por nombre..."


                                       required>


                                <i class="fa-solid fa-chevron-down ocean-buscador-flecha" aria-hidden="true"></i>


                                <div id="resultadosEditarPuertoMuelle" class="ocean-resultados-relacion" role="listbox" hidden></div>


                            </div>



                            <select id="editarPuertoMuelle"
                                    name="puerto"
                                    class="form-select ocean-select-relacion-original"
                                    aria-hidden="true"
                                    tabindex="-1"
                                    hidden>

                                <option value="">
                                    Seleccione un puerto
                                </option>

                                <c:forEach var="p" items="${DatosPuerto}">

                                    <option value="<c:out value='${p.id}'/>">

                                        <c:out value="${p.nombre}"/>

                                    </option>

                                </c:forEach>

                            </select>

                        </div>

                        <!-- NOMBRE -->

                        <div class="mb-3">

                            <label for="editarNombreMuelle"
                                   class="form-label">

                                Nombre

                            </label>

                            <input type="text"
                                   id="editarNombreMuelle"
                                   name="nombre"
                                   class="form-control"
                                   maxlength="100"
                                   required>

                        </div>

                        <!-- ESTADO -->

                        <div class="mb-3">

                            <label for="editarEstadoMuelle"
                                   class="form-label">

                                Estado

                            </label>

                            <select id="editarEstadoMuelle"
                                    name="estado"
                                    class="form-select"
                                    required>

                                <option value="Disponible">
                                    Disponible
                                </option>

                                <option value="Ocupado">
                                    Ocupado
                                </option>

                                <option value="En Mantenimiento">
                                    En Mantenimiento
                                </option>

                                <option value="Fuera de Servicio">
                                    Fuera de Servicio
                                </option>

                            </select>

                        </div>

                    </div>

                    <div class="modal-footer">

                        <button type="button"
                                class="btn btn-secondary"
                                data-bs-dismiss="modal">

                            Cancelar

                        </button>

                        <button type="submit"
                                name="modificar"
                                value="1"
                                class="btn btn-primary">

                            <i class="fa-solid fa-floppy-disk"></i>
                            Guardar cambios

                        </button>

                    </div>

                </form>

            </div>

        </div>

    </div>

    <!-- JAVASCRIPT -->

    <script src="resources/js/bootstrap.bundle.min.js"></script>
    <script src="resources/js/pagination.js"></script>
    <script src="resources/js/modales.js"></script>

<!-- BÚSQUEDA INTEGRADA DE PUERTO (AMBOS MODALES) -->
    <script>
        (function () {
            function normalizar(texto) {
                return String(texto || "")
                    .normalize("NFD")
                    .replace(/[\u0300-\u036f]/g, "")
                    .toLowerCase().trim();
            }

            document.querySelectorAll(".ocean-buscar-en-select").forEach(function (buscador) {
                const selector = document.getElementById(buscador.dataset.selectObjetivo);
                const contenedor = buscador.closest(".ocean-buscador-relacion");
                const resultados = contenedor.querySelector(".ocean-resultados-relacion");
                if (!selector || !resultados) return;

                // Conserva los IDs reales y las opciones recibidas desde el servidor.
                const catalogo = Array.from(selector.options).filter(function (opcion) {
                    return opcion.value !== "" && !opcion.disabled;
                });
                let coincidencias = [];
                let indiceActivo = -1;

                function textoOpcion(opcion) {
                    return opcion.textContent.trim().replace(/\s+/g, " ");
                }

                function cerrar() {
                    resultados.hidden = true;
                    buscador.setAttribute("aria-expanded", "false");
                    indiceActivo = -1;
                }

                function sincronizarDesdeSelect() {
                    const opcion = selector.options[selector.selectedIndex];
                    buscador.value = selector.value && opcion ? textoOpcion(opcion) : "";
                    buscador.setCustomValidity("");
                }

                function seleccionar(opcion) {
                    selector.value = opcion.value;
                    buscador.value = textoOpcion(opcion);
                    buscador.setCustomValidity("");
                    selector.dispatchEvent(new Event("change", { bubbles: true }));
                    cerrar();
                }

                function destacar() {
                    resultados.querySelectorAll("button[data-resultado]").forEach(function (boton, indice) {
                        boton.classList.toggle("ocean-opcion-activa", indice === indiceActivo);
                        boton.setAttribute("aria-selected", String(indice === indiceActivo));
                        if (indice === indiceActivo) boton.scrollIntoView({ block: "nearest" });
                    });
                }

                function filtrar() {
                    const filtro = normalizar(buscador.value);
                    coincidencias = catalogo.filter(function (opcion) {
                        return normalizar(textoOpcion(opcion)).includes(filtro);
                    });
                    indiceActivo = -1;
                    resultados.replaceChildren();

                    coincidencias.slice(0, 15).forEach(function (opcion, indice) {
                        const boton = document.createElement("button");
                        boton.type = "button";
                        boton.dataset.resultado = String(indice);
                        boton.setAttribute("role", "option");
                        boton.setAttribute("aria-selected", "false");
                        boton.textContent = textoOpcion(opcion);
                        boton.addEventListener("click", function () { seleccionar(opcion); });
                        resultados.appendChild(boton);
                    });

                    if (coincidencias.length === 0 || coincidencias.length > 15) {
                        const aviso = document.createElement("div");
                        aviso.className = "ocean-resultados-aviso";
                        aviso.textContent = coincidencias.length === 0
                            ? "No se encontraron coincidencias."
                            : "Se muestran 15 de " + coincidencias.length + ". Escribe más para precisar.";
                        resultados.appendChild(aviso);
                    }
                    resultados.hidden = false;
                    buscador.setAttribute("aria-expanded", "true");
                }

                buscador.addEventListener("focus", filtrar);
                buscador.addEventListener("input", function () {
                    // Si se escribe otra cosa, se invalida la elección anterior.
                    selector.value = "";
                    buscador.setCustomValidity("");
                    filtrar();
                });
                buscador.addEventListener("keydown", function (evento) {
                    if (evento.key === "Escape") {
                        cerrar();
                        return;
                    }
                    if (evento.key === "ArrowDown" || evento.key === "ArrowUp") {
                        evento.preventDefault();
                        if (resultados.hidden) filtrar();
                        const disponibles = Math.min(15, coincidencias.length);
                        if (!disponibles) return;
                        indiceActivo = evento.key === "ArrowDown"
                            ? Math.min(disponibles - 1, indiceActivo + 1)
                            : (indiceActivo < 0 ? disponibles - 1 : Math.max(0, indiceActivo - 1));
                        destacar();
                    } else if (evento.key === "Enter") {
                        // Enter elige una opción, nunca envía por accidente el formulario.
                        evento.preventDefault();
                        if (resultados.hidden) return;
                        const posicion = indiceActivo >= 0 ? indiceActivo : 0;
                        if (coincidencias[posicion]) seleccionar(coincidencias[posicion]);
                    }
                });

                // modales.js sigue asignando los valores al SELECT original en edición.
                selector.addEventListener("change", sincronizarDesdeSelect);
                const modal = buscador.closest(".modal");
                if (modal) {
                    modal.addEventListener("shown.bs.modal", function () {
                        sincronizarDesdeSelect();
                        cerrar();
                    });
                    modal.addEventListener("hidden.bs.modal", cerrar);
                }
                document.addEventListener("pointerdown", function (evento) {
                    if (!contenedor.contains(evento.target)) cerrar();
                });
            });

            // El texto visible debe corresponder a un ID seleccionado en la relación ER.
            document.querySelectorAll(".ocean-buscar-en-select").forEach(function (buscador) {
                const formulario = buscador.closest("form");
                if (!formulario || formulario.dataset.validacionRelaciones) return;
                formulario.dataset.validacionRelaciones = "1";
                formulario.addEventListener("submit", function (evento) {
                    for (const campo of formulario.querySelectorAll(".ocean-buscar-en-select")) {
                        const select = document.getElementById(campo.dataset.selectObjetivo);
                        campo.setCustomValidity(select && select.value
                            ? ""
                            : "Seleccione una opción válida de la lista.");
                        if (!campo.checkValidity()) {
                            evento.preventDefault();
                            campo.reportValidity();
                            campo.focus();
                            return;
                        }
                    }
                });
            });
        })();
    </script>

    <script>
        iniciarPaginacion("tablaMuelles", 20);
    </script>

</body>
</html>