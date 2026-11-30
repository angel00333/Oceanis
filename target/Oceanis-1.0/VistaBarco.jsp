
<%-- 
    Document   : VistaBarco
    Created on : 16 nov 2026, 5:51:22 p. m.
    Author     : a503o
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

    <title>Barcos - Oceanis System</title>

    <link rel="stylesheet"
          href="resources/css/bootstrap.min.css">

    <link rel="stylesheet"
          href="resources/fontawesome/css/all.css">

    <link rel="stylesheet"
          href="resources/css/Oceanis_dark.css">
</head>

<body class="ocean-dashboard-page">

    <jsp:include page="resources/components/navbar.jsp"/>

    <main class="container mt-4 mb-5">

        <!-- ENCABEZADO -->

        <div class="d-flex justify-content-between
                    align-items-center flex-wrap gap-3 mb-4">

            <div>
                <h2>Lista de barcos</h2>
                <p class="ocean-page-subtitle">
                    Administración de embarcaciones registradas.
                </p>
            </div>

            <button type="button"
                    class="btn btn-primary"
                    data-bs-toggle="modal"
                    data-bs-target="#modalNuevoBarco">

                <i class="fa-solid fa-plus"></i>
                Nuevo barco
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

        <form action="barco" method="get"
              class="ocean-search">

            <label for="buscarBarco">
                BUSCAR EMBARCACIÓN
            </label>

            <div class="input-group">

                <span class="input-group-text">
                    <i class="fa-solid fa-magnifying-glass"></i>
                </span>

                <input type="text"
                       id="buscarBarco"
                       name="texto"
                       class="form-control"
                       placeholder="Nombre, tipo o país..."
                       value="<c:out value='${param.texto}'/>">

                <button type="submit"
                        name="mostrar"
                        value="1"
                        class="btn btn-search">
                    Buscar
                </button>

                <a href="barco?mostrar=1"
                   class="btn btn-secondary">
                    Mostrar todos
                </a>

            </div>

        </form>

        <!-- LISTADO -->

        <div class="ocean-listado mt-4">

            <div class="ocean-table-responsive">

                <table id="tablaBarcos"
                       class="ocean-table ocean-table-striped ocean-table-hover">

                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>NOMBRE</th>
                            <th>TIPO</th>
                            <th>PAÍS</th>
                            <th>ACCIONES</th>
                        </tr>
                    </thead>

                    <tbody>

                        <c:forEach var="b" items="${DatosBarco}">

                            <tr>

                                <td>
                                    <c:out value="${b.id}"/>
                                </td>

                                <td>
                                    <c:out value="${b.nombre}"/>
                                </td>

                                <td>
                                    <c:out value="${b.tipo}"/>
                                </td>

                                <td>
                                    <c:out value="${b.pais}"/>
                                </td>

                                <td>

                                    <!-- EDITAR -->

                                    <button type="button"
                                            class="btn btn-success"
                                            title="Modificar barco"
                                            data-bs-toggle="modal"
                                            data-bs-target="#modalEditarBarco"
                                            data-id="<c:out value='${b.id}'/>"
                                            data-nombre="<c:out value='${b.nombre}'/>"
                                            data-tipo="<c:out value='${b.tipo}'/>"
                                            data-pais="<c:out value='${b.pais}'/>">

                                        <i class="fa-solid fa-pen-to-square"></i>

                                    </button>

                                    <!-- ELIMINAR -->

                                    <form action="barco"
                                          method="post"
                                          class="d-inline ocean-form-eliminar"
                                          data-confirmacion="¿Está seguro de eliminar este barco?">

                                        <input type="hidden"
                                               name="id"
                                               value="<c:out value='${b.id}'/>">

                                        <button type="submit"
                                                name="eliminar"
                                                value="1"
                                                class="btn btn-danger"
                                                title="Eliminar barco">

                                            <i class="fa-solid fa-trash"></i>

                                        </button>

                                    </form>

                                </td>

                            </tr>

                        </c:forEach>

                    </tbody>

                </table>

            </div>

            <jsp:include page="resources/components/pagination.jsp"/>

        </div>

        <c:if test="${empty DatosBarco}">
            <p class="ocean-empty-message mt-3">
                No se encontraron embarcaciones.
            </p>
        </c:if>

    </main>

    <!-- =====================================
         MODAL: NUEVO BARCO
         ===================================== -->

    <div class="modal fade ocean-modal-nuevo"
         id="modalNuevoBarco"
         tabindex="-1"
         aria-labelledby="tituloNuevoBarco"
         aria-hidden="true">

        <div class="modal-dialog modal-dialog-centered">

            <div class="modal-content ocean-modal">

                <div class="modal-header">

                    <h5 class="modal-title" id="tituloNuevoBarco">
                        <i class="fa-solid fa-ship"></i>
                        Registrar barco
                    </h5>

                    <button type="button"
                            class="btn-close btn-close-white"
                            data-bs-dismiss="modal"
                            aria-label="Cerrar"></button>

                </div>

                <form action="barco" method="post">

                    <div class="modal-body">

                        <div class="mb-3">

                            <label for="nuevoNombre"
                                   class="form-label">
                                Nombre
                            </label>

                            <input type="text"
                                   id="nuevoNombre"
                                   name="nombre"
                                   class="form-control"
                                   placeholder="Nombre del barco"
                                   maxlength="100"
                                   required>

                        </div>

                        <div class="mb-3">

                            <label for="nuevoTipo"
                                   class="form-label">
                                Tipo de barco
                            </label>

                            <select id="nuevoTipo"
                                    name="tipo"
                                    class="form-select"
                                    required>

                                <option value="">
                                    Seleccione un tipo
                                </option>

                                <option value="Portacontenedores">
                                    Portacontenedores
                                </option>

                                <option value="Granelero">
                                    Granelero
                                </option>

                                <option value="Petrolero">
                                    Petrolero
                                </option>

                                <option value="Carga General">
                                    Carga General
                                </option>

                                <option value="Pesquero">
                                    Pesquero
                                </option>

                                <option value="Pasajeros">
                                    Pasajeros
                                </option>

                                <option value="Otro">
                                    Otro
                                </option>

                            </select>

                        </div>

                        <div class="mb-3">

                            <label for="nuevoPais"
                                   class="form-label">
                                País
                            </label>

                            <input type="text"
                                   id="nuevoPais"
                                   name="pais"
                                   class="form-control"
                                   placeholder="País de procedencia"
                                   maxlength="100"
                                   required>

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
                            Guardar barco

                        </button>

                    </div>

                </form>

            </div>

        </div>

    </div>

    <!-- =====================================
         MODAL: MODIFICAR BARCO
         ===================================== -->

    <div class="modal fade ocean-modal-editar"
         id="modalEditarBarco"
         tabindex="-1"
         aria-labelledby="tituloEditarBarco"
         aria-hidden="true">

        <div class="modal-dialog modal-dialog-centered">

            <div class="modal-content ocean-modal">

                <div class="modal-header">

                    <h5 class="modal-title" id="tituloEditarBarco">
                        <i class="fa-solid fa-pen-to-square"></i>
                        Modificar barco
                    </h5>

                    <button type="button"
                            class="btn-close btn-close-white"
                            data-bs-dismiss="modal"
                            aria-label="Cerrar"></button>

                </div>

                <form action="barco" method="post">

                    <input type="hidden"
                           name="id">

                    <div class="modal-body">

                        <div class="mb-3">

                            <label for="editarNombre"
                                   class="form-label">
                                Nombre
                            </label>

                            <input type="text"
                                   id="editarNombre"
                                   name="nombre"
                                   class="form-control"
                                   maxlength="100"
                                   required>

                        </div>

                        <div class="mb-3">

                            <label for="editarTipo"
                                   class="form-label">
                                Tipo de barco
                            </label>

                            <select id="editarTipo"
                                    name="tipo"
                                    class="form-select"
                                    required>

                                <option value="Portacontenedores">
                                    Portacontenedores
                                </option>

                                <option value="Granelero">
                                    Granelero
                                </option>

                                <option value="Petrolero">
                                    Petrolero
                                </option>

                                <option value="Carga General">
                                    Carga General
                                </option>

                                <option value="Pesquero">
                                    Pesquero
                                </option>

                                <option value="Pasajeros">
                                    Pasajeros
                                </option>

                                <option value="Otro">
                                    Otro
                                </option>

                            </select>

                        </div>

                        <div class="mb-3">

                            <label for="editarPais"
                                   class="form-label">
                                País
                            </label>

                            <input type="text"
                                   id="editarPais"
                                   name="pais"
                                   class="form-control"
                                   maxlength="100"
                                   required>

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
        iniciarPaginacion("tablaBarcos", 5);
    </script>

</body>
</html>
