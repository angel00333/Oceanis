<%-- 
    Document   : Usuarios
    Created on : 17 nov 2026, 2:15:49 p.m.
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

    <title>Clientes - Oceanis System</title>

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

                <h2>Lista de clientes</h2>

                <p class="ocean-page-subtitle">
                    Administración de clientes registrados
                    en Oceanis System.
                </p>

            </div>

            <!-- BOTÓN NUEVO CLIENTE -->

            <button type="button"
                    class="btn btn-primary"
                    data-bs-toggle="modal"
                    data-bs-target="#modalNuevoCliente">

                <i class="fa-solid fa-plus"></i>
                Nuevo cliente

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

        <form action="cliente"
              method="get"
              class="ocean-search">

            <label for="buscarCliente">
                BUSCAR CLIENTE
            </label>

            <div class="input-group">

                <span class="input-group-text">

                    <i class="fa-solid fa-magnifying-glass"></i>

                </span>

                <input type="text"
                       id="buscarCliente"
                       name="texto"
                       class="form-control"
                       placeholder="Nombre o teléfono del cliente..."
                       value="<c:out value='${param.texto}'/>">

                <button type="submit"
                        name="mostrar"
                        value="1"
                        class="btn btn-search">

                    Buscar

                </button>

                <a href="cliente?mostrar=1"
                   class="btn btn-secondary">

                    Mostrar todos

                </a>

            </div>

        </form>

        <!-- LISTADO DE CLIENTES -->

        <div class="ocean-listado mt-4">

            <div class="ocean-table-responsive">

                <table id="tablaClientes"
                       class="ocean-table ocean-table-striped ocean-table-hover">

                    <thead>

                        <tr>
                            <th>ID</th>
                            <th>NOMBRE</th>
                            <th>TELÉFONO</th>
                            <th>ACCIONES</th>
                        </tr>

                    </thead>

                    <tbody>

                        <c:forEach var="cl" items="${DatosCliente}">

                            <tr>

                                <!-- ID -->

                                <td>
                                    <c:out value="${cl.id}"/>
                                </td>

                                <!-- NOMBRE -->

                                <td>

                                    <i class="fa-solid fa-user ocean-cliente-icon"></i>

                                    <c:out value="${cl.nombre}"/>

                                </td>

                                <!-- TELÉFONO -->

                                <td>

                                    <i class="fa-solid fa-phone ocean-cliente-phone-icon"></i>

                                    <c:out value="${cl.telefono}"/>

                                </td>

                                <!-- ACCIONES -->

                                <td>

                                    <!-- MODIFICAR -->

                                    <button type="button"
                                            class="btn btn-success"
                                            title="Modificar cliente"
                                            data-bs-toggle="modal"
                                            data-bs-target="#modalEditarCliente"
                                            data-id="<c:out value='${cl.id}'/>"
                                            data-nombre="<c:out value='${cl.nombre}'/>"
                                            data-telefono="<c:out value='${cl.telefono}'/>">

                                        <i class="fa-solid fa-pen-to-square"></i>

                                    </button>

                                    <!-- ELIMINAR -->

                                    <form action="cliente"
                                          method="post"
                                          class="d-inline ocean-form-eliminar"
                                          data-confirmacion="¿Está seguro de eliminar este cliente?">

                                        <input type="hidden"
                                               name="id"
                                               value="<c:out value='${cl.id}'/>">

                                        <button type="submit"
                                                name="eliminar"
                                                value="1"
                                                class="btn btn-danger"
                                                title="Eliminar cliente">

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

        <c:if test="${empty DatosCliente}">

            <p class="ocean-empty-message mt-3">

                No se encontraron clientes registrados.

            </p>

        </c:if>

    </main>

    <!-- =====================================
         MODAL: REGISTRAR CLIENTE
         ===================================== -->

    <div class="modal fade ocean-modal-nuevo"
         id="modalNuevoCliente"
         tabindex="-1"
         aria-labelledby="tituloNuevoCliente"
         aria-hidden="true">

        <div class="modal-dialog modal-dialog-centered">

            <div class="modal-content ocean-modal">

                <!-- ENCABEZADO -->

                <div class="modal-header">

                    <h5 class="modal-title"
                        id="tituloNuevoCliente">

                        <i class="fa-solid fa-user-plus"></i>
                        Registrar cliente

                    </h5>

                    <button type="button"
                            class="btn-close btn-close-white"
                            data-bs-dismiss="modal"
                            aria-label="Cerrar"></button>

                </div>

                <!-- FORMULARIO -->

                <form action="cliente" method="post">

                    <div class="modal-body">

                        <!-- NOMBRE -->

                        <div class="mb-3">

                            <label for="nuevoNombreCliente"
                                   class="form-label">

                                Nombre del cliente

                            </label>

                            <input type="text"
                                   id="nuevoNombreCliente"
                                   name="nombre"
                                   class="form-control"
                                   placeholder="Nombre completo del cliente"
                                   maxlength="100"
                                   required>

                        </div>

                        <!-- TELÉFONO -->

                        <div class="mb-3">

                            <label for="nuevoTelefonoCliente"
                                   class="form-label">

                                Teléfono

                            </label>

                            <input type="tel"
                                   id="nuevoTelefonoCliente"
                                   name="telefono"
                                   class="form-control"
                                   placeholder="Número de teléfono"
                                   maxlength="20"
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
                            Guardar cliente

                        </button>

                    </div>

                </form>

            </div>

        </div>

    </div>

    <!-- =====================================
         MODAL: MODIFICAR CLIENTE
         ===================================== -->

    <div class="modal fade ocean-modal-editar"
         id="modalEditarCliente"
         tabindex="-1"
         aria-labelledby="tituloEditarCliente"
         aria-hidden="true">

        <div class="modal-dialog modal-dialog-centered">

            <div class="modal-content ocean-modal">

                <!-- ENCABEZADO -->

                <div class="modal-header">

                    <h5 class="modal-title"
                        id="tituloEditarCliente">

                        <i class="fa-solid fa-user-pen"></i>
                        Modificar cliente

                    </h5>

                    <button type="button"
                            class="btn-close btn-close-white"
                            data-bs-dismiss="modal"
                            aria-label="Cerrar"></button>

                </div>

                <!-- FORMULARIO -->

                <form action="cliente" method="post">

                    <!-- ID DEL CLIENTE -->

                    <input type="hidden"
                           name="id">

                    <div class="modal-body">

                        <!-- NOMBRE -->

                        <div class="mb-3">

                            <label for="editarNombreCliente"
                                   class="form-label">

                                Nombre del cliente

                            </label>

                            <input type="text"
                                   id="editarNombreCliente"
                                   name="nombre"
                                   class="form-control"
                                   maxlength="100"
                                   required>

                        </div>

                        <!-- TELÉFONO -->

                        <div class="mb-3">

                            <label for="editarTelefonoCliente"
                                   class="form-label">

                                Teléfono

                            </label>

                            <input type="tel"
                                   id="editarTelefonoCliente"
                                   name="telefono"
                                   class="form-control"
                                   maxlength="20"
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
        iniciarPaginacion("tablaClientes", 20);
    </script>

</body>
</html>
