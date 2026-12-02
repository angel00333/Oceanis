<%-- 
    Document   : VistaAtraque
    Created on : 17 nov 2026, 3:41:19 p.m.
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

    <title>Atraques - Oceanis System</title>

    <link rel="stylesheet"
          href="resources/css/bootstrap.min.css">

    <link rel="stylesheet"
          href="resources/fontawesome/css/all.css">

    <link rel="stylesheet"
          href="resources/css/Oceanis_dark.css">

<!-- ESTILOS SOLO PARA LOS SELECTORES BUSCABLES DE BARCO Y MUELLE -->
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

                <h2>Lista de atraques</h2>

                <p class="ocean-page-subtitle">
                    Administración de operaciones de atraque,
                    embarcaciones y asignación de muelles.
                </p>

            </div>

            <!-- NUEVO ATRAQUE -->

            <button type="button"
                    class="btn btn-primary"
                    data-bs-toggle="modal"
                    data-bs-target="#modalNuevoAtraque">

                <i class="fa-solid fa-plus"></i>
                Nuevo atraque

            </button>

        </div>

        <!-- MENSAJES DEL CONTROLLER -->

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

        <form action="atraque"
              method="get"
              class="ocean-search">

            <label for="buscarAtraque">
                BUSCAR ATRAQUE
            </label>

            <div class="input-group">

                <span class="input-group-text">

                    <i class="fa-solid fa-magnifying-glass"></i>

                </span>

                <input type="text"
                       id="buscarAtraque"
                       name="texto"
                       class="form-control"
                       placeholder="Barco, muelle o estado..."
                       value="<c:out value='${param.texto}'/>">

                <button type="submit"
                        name="mostrar"
                        value="1"
                        class="btn btn-search">

                    Buscar

                </button>

                <a href="atraque?mostrar=1"
                   class="btn btn-secondary">

                    Mostrar todos

                </a>

            </div>

        </form>

        <!-- LISTADO DE ATRAQUES -->

        <div class="ocean-listado mt-4">

            <div class="ocean-table-responsive">

                <table id="tablaAtraques"
                       class="ocean-table ocean-table-striped ocean-table-hover">

                    <thead>

                        <tr>
                            <th>ID</th>
                            <th>BARCO</th>
                            <th>MUELLE</th>
                            <th>PUERTO</th>
                            <th>FECHA LLEGADA</th>
                            <th>FECHA SALIDA</th>
                            <th>ESTADO</th>
                            <th>ACCIONES</th>
                        </tr>

                    </thead>

                    <tbody>

                        <c:forEach var="a" items="${DatosAtraque}">

                            <tr>

                                <!-- ID -->

                                <td>
                                    <c:out value="${a.id}"/>
                                </td>

                                <!-- BARCO -->

                                <td>

                                    <i class="fa-solid fa-ship
                                              ocean-atraque-barco-icon"></i>

                                    <c:out value="${a.barco.nombre}"/>

                                </td>

                                <!-- MUELLE -->

                                <td>

                                    <i class="fa-solid fa-anchor
                                              ocean-atraque-muelle-icon"></i>

                                    <c:out value="${a.muelle.nombre}"/>

                                </td>

                                <!-- PUERTO -->

                                <td>
                                    <c:out value="${a.muelle.puerto.nombre}"/>
                                </td>

                                <!-- FECHA LLEGADA -->

                                <td class="ocean-atraque-fecha">

                                    <i class="fa-regular fa-calendar"></i>

                                    <c:out value="${a.fecha_llegada}"/>

                                </td>

                                <!-- FECHA SALIDA -->

                                <td class="ocean-atraque-fecha">

                                    <c:choose>

                                        <c:when test="${not empty a.fecha_salida}">

                                            <i class="fa-regular fa-calendar-check"></i>

                                            <c:out value="${a.fecha_salida}"/>

                                        </c:when>

                                        <c:otherwise>

                                            <span class="ocean-atraque-sin-salida">
                                                Sin definir
                                            </span>

                                        </c:otherwise>

                                    </c:choose>

                                </td>

                                <!-- ESTADO -->

                                <td>

                                    <c:choose>

                                        <c:when test="${a.estado == 'Programado'}">

                                            <span class="ocean-atraque-estado ocean-atraque-programado">

                                                <i class="fa-solid fa-clock"></i>
                                                Programado

                                            </span>

                                        </c:when>

                                        <c:when test="${a.estado == 'En Operación'}">

                                            <span class="ocean-atraque-estado ocean-atraque-operacion">

                                                <i class="fa-solid fa-gears"></i>
                                                En Operación

                                            </span>

                                        </c:when>

                                        <c:when test="${a.estado == 'Finalizado'}">

                                            <span class="ocean-atraque-estado ocean-atraque-finalizado">

                                                <i class="fa-solid fa-circle-check"></i>
                                                Finalizado

                                            </span>

                                        </c:when>

                                        <c:otherwise>

                                            <span class="ocean-atraque-estado">
                                                <c:out value="${a.estado}"/>
                                            </span>

                                        </c:otherwise>

                                    </c:choose>

                                </td>

                                <!-- ACCIONES -->

                                <td class="ocean-atraque-acciones">

                                    <!-- MODIFICAR -->

                                    <button type="button"
                                            class="btn btn-success"
                                            title="Modificar atraque"
                                            data-bs-toggle="modal"
                                            data-bs-target="#modalEditarAtraque"
                                            data-id="<c:out value='${a.id}'/>"
                                            data-barco="<c:out value='${a.barco.id}'/>"
                                            data-muelle="<c:out value='${a.muelle.id}'/>"
                                            data-fecha_llegada="<c:out value='${a.fecha_llegada}'/>"
                                            data-fecha_salida="<c:out value='${a.fecha_salida}'/>"
                                            data-estado="<c:out value='${a.estado}'/>">

                                        <i class="fa-solid fa-pen-to-square"></i>

                                    </button>

                                    <!-- ELIMINAR -->

                                    <form action="atraque"
                                          method="post"
                                          class="d-inline ocean-form-eliminar"
                                          data-confirmacion="¿Está seguro de eliminar este atraque?">

                                        <input type="hidden"
                                               name="id"
                                               value="<c:out value='${a.id}'/>">

                                        <button type="submit"
                                                name="eliminar"
                                                value="1"
                                                class="btn btn-danger"
                                                title="Eliminar atraque">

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

        <!-- SIN REGISTROS -->

        <c:if test="${empty DatosAtraque}">

            <p class="ocean-empty-message mt-3">
                No se encontraron atraques registrados.
            </p>

        </c:if>

    </main>

    <!-- =====================================
         MODAL: REGISTRAR ATRAQUE
         ===================================== -->

    <div class="modal fade ocean-modal-nuevo"
         id="modalNuevoAtraque"
         tabindex="-1"
         aria-labelledby="tituloNuevoAtraque"
         aria-hidden="true">

        <div class="modal-dialog modal-dialog-centered
                    modal-dialog-scrollable">

            <div class="modal-content ocean-modal">

                <div class="modal-header">

                    <h5 class="modal-title" id="tituloNuevoAtraque">

                        <i class="fa-solid fa-ship"></i>
                        Registrar atraque

                    </h5>

                    <button type="button"
                            class="btn-close btn-close-white"
                            data-bs-dismiss="modal"
                            aria-label="Cerrar"></button>

                </div>

                <form action="atraque" method="post">

                    <div class="modal-body">

                        <!-- BARCO -->

                        <div class="mb-3">

                            <label for="buscadorNuevoBarcoAtraque"
                                   class="form-label">

                                Barco

                            </label>

                            <div class="ocean-buscador-relacion">
                                <i class="fa-solid fa-magnifying-glass ocean-buscador-icono" aria-hidden="true"></i>
                                <input id="buscadorNuevoBarcoAtraque"
                                       type="text"
                                       class="form-control ocean-buscar-en-select"
                                       data-select-objetivo="nuevoBarcoAtraque"
                                       role="combobox"
                                       aria-label="Buscar barco"
                                       aria-autocomplete="list"
                                       aria-controls="resultadosNuevoBarcoAtraque"
                                       aria-haspopup="listbox"
                                       aria-expanded="false"
                                       autocomplete="off"
                                       placeholder="Buscar por nombre o tipo de barco..."
                                       required>
                                <i class="fa-solid fa-chevron-down ocean-buscador-flecha" aria-hidden="true"></i>
                                <div id="resultadosNuevoBarcoAtraque" class="ocean-resultados-relacion" role="listbox" hidden></div>
                            </div>

                            <select id="nuevoBarcoAtraque"
                                    name="barco"
                                    class="form-select ocean-select-relacion-original"
                                     aria-hidden="true"
                                     tabindex="-1"
                                     hidden>

                                <option value="">
                                    Seleccione un barco
                                </option>

                                <c:forEach var="b" items="${DatosBarco}">

                                    <option value="<c:out value='${b.id}'/>">

                                        <c:out value="${b.nombre}"/>
                                        - <c:out value="${b.tipo}"/>

                                    </option>

                                </c:forEach>

                            </select>

                        </div>

                        <!-- MUELLE -->

                        <div class="mb-3">

                            <label for="buscadorNuevoMuelleAtraque"
                                   class="form-label">

                                Muelle

                            </label>

                            <div class="ocean-buscador-relacion">
                                <i class="fa-solid fa-magnifying-glass ocean-buscador-icono" aria-hidden="true"></i>
                                <input id="buscadorNuevoMuelleAtraque"
                                       type="text"
                                       class="form-control ocean-buscar-en-select"
                                       data-select-objetivo="nuevoMuelleAtraque"
                                       role="combobox"
                                       aria-label="Buscar muelle"
                                       aria-autocomplete="list"
                                       aria-controls="resultadosNuevoMuelleAtraque"
                                       aria-haspopup="listbox"
                                       aria-expanded="false"
                                       autocomplete="off"
                                       placeholder="Buscar muelle, puerto o estado..."
                                       required>
                                <i class="fa-solid fa-chevron-down ocean-buscador-flecha" aria-hidden="true"></i>
                                <div id="resultadosNuevoMuelleAtraque" class="ocean-resultados-relacion" role="listbox" hidden></div>
                            </div>

                            <select id="nuevoMuelleAtraque"
                                    name="muelle"
                                    class="form-select ocean-select-relacion-original"
                                     aria-hidden="true"
                                     tabindex="-1"
                                     hidden>

                                <option value="">
                                    Seleccione un muelle
                                </option>

                                <c:forEach var="m" items="${DatosMuelle}">

                                    <option value="<c:out value='${m.id}'/>">

                                        <c:out value="${m.nombre}"/>
                                        - <c:out value="${m.puerto.nombre}"/>
                                        - <c:out value="${m.estado}"/>

                                    </option>

                                </c:forEach>

                            </select>

                        </div>

                        <!-- FECHA LLEGADA -->

                        <div class="mb-3">

                            <label for="nuevaFechaLlegada"
                                   class="form-label">

                                Fecha y hora de llegada

                            </label>

                            <input type="datetime-local"
                                   id="nuevaFechaLlegada"
                                   name="fecha_llegada"
                                   class="form-control"
                                   step="60"
                                   required>

                        </div>

                        <!-- FECHA SALIDA -->

                        <div class="mb-3">

                            <label for="nuevaFechaSalida"
                                   class="form-label">

                                Fecha y hora de salida

                            </label>

                            <input type="datetime-local"
                                   id="nuevaFechaSalida"
                                   name="fecha_salida"
                                   class="form-control"
                                   step="60">

                            <small class="ocean-atraque-ayuda">
                                Campo opcional. La salida no puede
                                ser anterior a la llegada.
                            </small>

                        </div>

                        <!-- ESTADO -->

                        <div class="mb-3">

                            <label for="nuevoEstadoAtraque"
                                   class="form-label">

                                Estado del atraque

                            </label>

                            <select id="nuevoEstadoAtraque"
                                    name="estado"
                                    class="form-select"
                                    required>

                                <option value="">
                                    Seleccione un estado
                                </option>

                                <option value="Programado">
                                    Programado
                                </option>

                                <option value="En Operación">
                                    En Operación
                                </option>

                                <option value="Finalizado">
                                    Finalizado
                                </option>

                            </select>

                        </div>

                    </div>

                    <!-- BOTONES -->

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
                            Guardar atraque

                        </button>

                    </div>

                </form>

            </div>

        </div>

    </div>

    <!-- =====================================
         MODAL: MODIFICAR ATRAQUE
         ===================================== -->

    <div class="modal fade ocean-modal-editar"
         id="modalEditarAtraque"
         tabindex="-1"
         aria-labelledby="tituloEditarAtraque"
         aria-hidden="true">

        <div class="modal-dialog modal-dialog-centered
                    modal-dialog-scrollable">

            <div class="modal-content ocean-modal">

                <div class="modal-header">

                    <h5 class="modal-title" id="tituloEditarAtraque">

                        <i class="fa-solid fa-pen-to-square"></i>
                        Modificar atraque

                    </h5>

                    <button type="button"
                            class="btn-close btn-close-white"
                            data-bs-dismiss="modal"
                            aria-label="Cerrar"></button>

                </div>

                <form action="atraque" method="post">

                    <!-- ID DEL ATRAQUE -->

                    <input type="hidden"
                           name="id">

                    <div class="modal-body">

                        <!-- BARCO -->

                        <div class="mb-3">

                            <label for="buscadorEditarBarcoAtraque"
                                   class="form-label">

                                Barco

                            </label>

                            <div class="ocean-buscador-relacion">
                                <i class="fa-solid fa-magnifying-glass ocean-buscador-icono" aria-hidden="true"></i>
                                <input id="buscadorEditarBarcoAtraque"
                                       type="text"
                                       class="form-control ocean-buscar-en-select"
                                       data-select-objetivo="editarBarcoAtraque"
                                       role="combobox"
                                       aria-label="Buscar barco"
                                       aria-autocomplete="list"
                                       aria-controls="resultadosEditarBarcoAtraque"
                                       aria-haspopup="listbox"
                                       aria-expanded="false"
                                       autocomplete="off"
                                       placeholder="Buscar por nombre o tipo de barco..."
                                       required>
                                <i class="fa-solid fa-chevron-down ocean-buscador-flecha" aria-hidden="true"></i>
                                <div id="resultadosEditarBarcoAtraque" class="ocean-resultados-relacion" role="listbox" hidden></div>
                            </div>

                            <select id="editarBarcoAtraque"
                                    name="barco"
                                    class="form-select ocean-select-relacion-original"
                                     aria-hidden="true"
                                     tabindex="-1"
                                     hidden>

                                <option value="">
                                    Seleccione un barco
                                </option>

                                <c:forEach var="b" items="${DatosBarco}">

                                    <option value="<c:out value='${b.id}'/>">

                                        <c:out value="${b.nombre}"/>
                                        - <c:out value="${b.tipo}"/>

                                    </option>

                                </c:forEach>

                            </select>

                        </div>

                        <!-- MUELLE -->

                        <div class="mb-3">

                            <label for="buscadorEditarMuelleAtraque"
                                   class="form-label">

                                Muelle

                            </label>

                            <div class="ocean-buscador-relacion">
                                <i class="fa-solid fa-magnifying-glass ocean-buscador-icono" aria-hidden="true"></i>
                                <input id="buscadorEditarMuelleAtraque"
                                       type="text"
                                       class="form-control ocean-buscar-en-select"
                                       data-select-objetivo="editarMuelleAtraque"
                                       role="combobox"
                                       aria-label="Buscar muelle"
                                       aria-autocomplete="list"
                                       aria-controls="resultadosEditarMuelleAtraque"
                                       aria-haspopup="listbox"
                                       aria-expanded="false"
                                       autocomplete="off"
                                       placeholder="Buscar muelle, puerto o estado..."
                                       required>
                                <i class="fa-solid fa-chevron-down ocean-buscador-flecha" aria-hidden="true"></i>
                                <div id="resultadosEditarMuelleAtraque" class="ocean-resultados-relacion" role="listbox" hidden></div>
                            </div>

                            <select id="editarMuelleAtraque"
                                    name="muelle"
                                    class="form-select ocean-select-relacion-original"
                                     aria-hidden="true"
                                     tabindex="-1"
                                     hidden>

                                <option value="">
                                    Seleccione un muelle
                                </option>

                                <c:forEach var="m" items="${DatosMuelle}">

                                    <option value="<c:out value='${m.id}'/>">

                                        <c:out value="${m.nombre}"/>
                                        - <c:out value="${m.puerto.nombre}"/>
                                        - <c:out value="${m.estado}"/>

                                    </option>

                                </c:forEach>

                            </select>

                        </div>

                        <!-- FECHA LLEGADA -->

                        <div class="mb-3">

                            <label for="editarFechaLlegada"
                                   class="form-label">

                                Fecha y hora de llegada

                            </label>

                            <input type="datetime-local"
                                   id="editarFechaLlegada"
                                   name="fecha_llegada"
                                   class="form-control"
                                   step="60"
                                   required>

                        </div>

                        <!-- FECHA SALIDA -->

                        <div class="mb-3">

                            <label for="editarFechaSalida"
                                   class="form-label">

                                Fecha y hora de salida

                            </label>

                            <input type="datetime-local"
                                   id="editarFechaSalida"
                                   name="fecha_salida"
                                   class="form-control"
                                   step="60">

                            <small class="ocean-atraque-ayuda">
                                Deje vacío si todavía no se
                                ha establecido una salida.
                            </small>

                        </div>

                        <!-- ESTADO -->

                        <div class="mb-3">

                            <label for="editarEstadoAtraque"
                                   class="form-label">

                                Estado del atraque

                            </label>

                            <select id="editarEstadoAtraque"
                                    name="estado"
                                    class="form-select"
                                    required>

                                <option value="Programado">
                                    Programado
                                </option>

                                <option value="En Operación">
                                    En Operación
                                </option>

                                <option value="Finalizado">
                                    Finalizado
                                </option>

                            </select>

                        </div>

                    </div>

                    <!-- BOTONES -->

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

    <!-- SCRIPTS -->

    <script src="resources/js/bootstrap.bundle.min.js"></script>
    <script src="resources/js/pagination.js"></script>
    <script src="resources/js/modales.js"></script>

<!-- BÚSQUEDA INTEGRADA DE BARCO Y MUELLE (AMBOS MODALES) -->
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
        iniciarPaginacion("tablaAtraques", 20);
    </script>

</body>
</html>