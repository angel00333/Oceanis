<%-- 
    Document   : VistaPuerto
    Created on : 17 nov 2026, 12:28:02 p.m.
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

    <title>Puertos - Oceanis System</title>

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

                <h2>Lista de puertos</h2>

                <p class="ocean-page-subtitle">
                    Administración de instalaciones portuarias
                    registradas en Oceanis System.
                </p>

            </div>

            <!-- NUEVO PUERTO -->

            <button type="button"
                    class="btn btn-primary"
                    data-bs-toggle="modal"
                    data-bs-target="#modalNuevoPuerto">

                <i class="fa-solid fa-plus"></i>
                Nuevo puerto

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

        <form action="puerto"
              method="get"
              class="ocean-search">

            <label for="buscarPuerto">
                BUSCAR PUERTO
            </label>

            <div class="input-group">

                <span class="input-group-text">

                    <i class="fa-solid fa-magnifying-glass"></i>

                </span>

                <input type="text"
                       id="buscarPuerto"
                       name="texto"
                       class="form-control"
                       placeholder="Nombre o dirección del puerto..."
                       value="<c:out value='${param.texto}'/>">

                <button type="submit"
                        name="mostrar"
                        value="1"
                        class="btn btn-search">

                    Buscar

                </button>

                <a href="puerto?mostrar=1"
                   class="btn btn-secondary">

                    Mostrar todos

                </a>

            </div>

        </form>

        <!-- LISTADO DE PUERTOS -->

        <div class="ocean-listado mt-4">

            <div class="ocean-table-responsive">

                <table id="tablaPuertos"
                       class="ocean-table ocean-table-striped ocean-table-hover">

                    <thead>

                        <tr>
                            <th>ID</th>
                            <th>NOMBRE</th>
                            <th>DIRECCIÓN</th>
                            <th>ACCIONES</th>
                        </tr>

                    </thead>

                    <tbody>

                        <c:forEach var="p" items="${DatosPuerto}">

                            <tr>

                                <!-- ID -->

                                <td>
                                    <c:out value="${p.id}"/>
                                </td>

                                <!-- NOMBRE -->

                                <td>

                                    <i class="fa-solid fa-anchor ocean-puerto-icon"></i>

                                    <c:out value="${p.nombre}"/>

                                </td>

                                <!-- DIRECCIÓN -->

                                <td>

                                    <i class="fa-solid fa-location-dot ocean-puerto-location-icon"></i>

                                    <c:out value="${p.direccion}"/>

                                </td>

                                <!-- ACCIONES -->

                                <td>

                                    <!-- MODIFICAR -->

                                    <button type="button"
                                            class="btn btn-success"
                                            title="Modificar puerto"
                                            data-bs-toggle="modal"
                                            data-bs-target="#modalEditarPuerto"
                                            data-id="<c:out value='${p.id}'/>"
                                            data-nombre="<c:out value='${p.nombre}'/>"
                                            data-direccion="<c:out value='${p.direccion}'/>">

                                        <i class="fa-solid fa-pen-to-square"></i>

                                    </button>

                                    <!-- ELIMINAR -->

                                    <form action="puerto"
                                          method="post"
                                          class="d-inline ocean-form-eliminar"
                                          data-confirmacion="¿Está seguro de eliminar este puerto?">

                                        <input type="hidden"
                                               name="id"
                                               value="<c:out value='${p.id}'/>">

                                        <button type="submit"
                                                name="eliminar"
                                                value="1"
                                                class="btn btn-danger"
                                                title="Eliminar puerto">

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

        <c:if test="${empty DatosPuerto}">

            <p class="ocean-empty-message mt-3">
                No se encontraron puertos registrados.
            </p>

        </c:if>

    </main>

    <!-- =====================================
         MODAL: REGISTRAR PUERTO
         ===================================== -->

    <div class="modal fade ocean-modal-nuevo"
         id="modalNuevoPuerto"
         tabindex="-1"
         aria-labelledby="tituloNuevoPuerto"
         aria-hidden="true">

        <div class="modal-dialog modal-dialog-centered">

            <div class="modal-content ocean-modal">

                <!-- ENCABEZADO -->

                <div class="modal-header">

                    <h5 class="modal-title"
                        id="tituloNuevoPuerto">

                        <i class="fa-solid fa-anchor"></i>
                        Registrar puerto

                    </h5>

                    <button type="button"
                            class="btn-close btn-close-white"
                            data-bs-dismiss="modal"
                            aria-label="Cerrar"></button>

                </div>

                <!-- FORMULARIO -->

                <form action="puerto" method="post">

                    <div class="modal-body">

                        <!-- NOMBRE -->

                        <div class="mb-3">

                            <label for="nuevoNombrePuerto"
                                   class="form-label">

                                Nombre del puerto

                            </label>

                            <input type="text"
                                   id="nuevoNombrePuerto"
                                   name="nombre"
                                   class="form-control"
                                   placeholder="Nombre del puerto"
                                   maxlength="100"
                                   required>

                        </div>

                        <!-- DIRECCIÓN -->

                        <div class="mb-3">

                            <label for="nuevaDireccionPuerto"
                                   class="form-label">

                                Dirección

                            </label>

                            <input type="text"
                                   id="nuevaDireccionPuerto"
                                   name="direccion"
                                   class="form-control"
                                   placeholder="Dirección del puerto"
                                   maxlength="255"
                                   required>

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
                            Guardar puerto

                        </button>

                    </div>

                </form>

            </div>

        </div>

    </div>

    <!-- =====================================
         MODAL: MODIFICAR PUERTO
         ===================================== -->

    <div class="modal fade ocean-modal-editar"
         id="modalEditarPuerto"
         tabindex="-1"
         aria-labelledby="tituloEditarPuerto"
         aria-hidden="true">

        <div class="modal-dialog modal-dialog-centered">

            <div class="modal-content ocean-modal">

                <!-- ENCABEZADO -->

                <div class="modal-header">

                    <h5 class="modal-title"
                        id="tituloEditarPuerto">

                        <i class="fa-solid fa-pen-to-square"></i>
                        Modificar puerto

                    </h5>

                    <button type="button"
                            class="btn-close btn-close-white"
                            data-bs-dismiss="modal"
                            aria-label="Cerrar"></button>

                </div>

                <!-- FORMULARIO -->

                <form action="puerto" method="post">

                    <!-- ID DEL PUERTO -->

                    <input type="hidden"
                           name="id">

                    <div class="modal-body">

                        <!-- NOMBRE -->

                        <div class="mb-3">

                            <label for="editarNombrePuerto"
                                   class="form-label">

                                Nombre del puerto

                            </label>

                            <input type="text"
                                   id="editarNombrePuerto"
                                   name="nombre"
                                   class="form-control"
                                   maxlength="100"
                                   required>

                        </div>

                        <!-- DIRECCIÓN -->

                        <div class="mb-3">

                            <label for="editarDireccionPuerto"
                                   class="form-label">

                                Dirección

                            </label>

                            <input type="text"
                                   id="editarDireccionPuerto"
                                   name="direccion"
                                   class="form-control"
                                   maxlength="255"
                                   required>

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
        iniciarPaginacion("tablaPuertos", 20);
    </script>

</body>
</html>
