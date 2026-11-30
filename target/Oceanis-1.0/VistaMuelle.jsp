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

                            <label for="nuevoPuertoMuelle"
                                   class="form-label">

                                Puerto

                            </label>

                            <select id="nuevoPuertoMuelle"
                                    name="puerto"
                                    class="form-select"
                                    required>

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

                            <label for="editarPuertoMuelle"
                                   class="form-label">

                                Puerto

                            </label>

                            <select id="editarPuertoMuelle"
                                    name="puerto"
                                    class="form-select"
                                    required>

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

    <script>
        iniciarPaginacion("tablaMuelles", 20);
    </script>

</body>
</html>
