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

                            <label for="nuevoBarcoAtraque"
                                   class="form-label">

                                Barco

                            </label>

                            <select id="nuevoBarcoAtraque"
                                    name="barco"
                                    class="form-select"
                                    required>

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

                            <label for="nuevoMuelleAtraque"
                                   class="form-label">

                                Muelle

                            </label>

                            <select id="nuevoMuelleAtraque"
                                    name="muelle"
                                    class="form-select"
                                    required>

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

                            <label for="editarBarcoAtraque"
                                   class="form-label">

                                Barco

                            </label>

                            <select id="editarBarcoAtraque"
                                    name="barco"
                                    class="form-select"
                                    required>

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

                            <label for="editarMuelleAtraque"
                                   class="form-label">

                                Muelle

                            </label>

                            <select id="editarMuelleAtraque"
                                    name="muelle"
                                    class="form-select"
                                    required>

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

    <script>
        iniciarPaginacion("tablaAtraques", 20);
    </script>

</body>
</html>
