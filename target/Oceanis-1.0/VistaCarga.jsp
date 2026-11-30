<%-- 
    Document   : VistaCarga
    Created on : 17 nov 2026, 4:28:26 p.m.
    Author     : AB_Geo
--%>


<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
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

    <title>Cargas - Oceanis System</title>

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
                <h2>Lista de cargas</h2>

                <p class="ocean-page-subtitle">
                    Administración de mercancías y cargas
                    asociadas a los atraques portuarios.
                </p>
            </div>

            <button type="button"
                    class="btn btn-primary"
                    data-bs-toggle="modal"
                    data-bs-target="#modalNuevaCarga">

                <i class="fa-solid fa-plus"></i>
                Nueva carga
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

        <form action="carga"
              method="get"
              class="ocean-search">

            <label for="buscarCarga">
                BUSCAR CARGA
            </label>

            <div class="input-group">

                <span class="input-group-text">
                    <i class="fa-solid fa-magnifying-glass"></i>
                </span>

                <input type="text"
                       id="buscarCarga"
                       name="texto"
                       class="form-control"
                       placeholder="Descripción, tipo, cliente o unidad..."
                       value="<c:out value='${param.texto}'/>">

                <button type="submit"
                        name="mostrar"
                        value="1"
                        class="btn btn-search">
                    Buscar
                </button>

                <a href="carga?mostrar=1"
                   class="btn btn-secondary">
                    Mostrar todos
                </a>

            </div>

        </form>

        <!-- LISTADO DE CARGAS -->

        <div class="ocean-listado mt-4">

            <div class="ocean-table-responsive">

                <table id="tablaCargas"
                       class="ocean-table ocean-table-striped ocean-table-hover">

                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>ATRAQUE</th>
                            <th>CLIENTE</th>
                            <th>DESCRIPCIÓN</th>
                            <th>PESO</th>
                            <th>TIPO</th>
                            <th>ACCIONES</th>
                        </tr>
                    </thead>

                    <tbody>

                        <c:forEach var="cg" items="${DatosCarga}">

                            <tr>

                                <!-- ID -->

                                <td>
                                    <c:out value="${cg.id}"/>
                                </td>

                                <!-- ATRAQUE -->

                                <td>
                                    <i class="fa-solid fa-ship ocean-carga-atraque-icon"></i>

                                    #<c:out value="${cg.atraque.id}"/>
                                </td>

                                <!-- CLIENTE -->

                                <td>
                                    <i class="fa-solid fa-user ocean-carga-cliente-icon"></i>

                                    <c:out value="${cg.cliente.nombre}"/>
                                </td>

                                <!-- DESCRIPCIÓN -->

                                <td class="ocean-carga-descripcion">
                                    <c:out value="${cg.descripcion}"/>
                                </td>

                                <!-- PESO Y UNIDAD -->

                                <td>
                                    <span class="ocean-carga-peso">

                                        <fmt:formatNumber
                                            value="${cg.peso}"
                                            pattern="#,##0.00"/>

                                        <c:out value="${cg.unidad_medida}"/>

                                    </span>
                                </td>

                                <!-- TIPO -->

                                <td>
                                    <span class="ocean-carga-tipo">

                                        <i class="fa-solid fa-box"></i>

                                        <c:out value="${cg.tipo}"/>

                                    </span>
                                </td>

                                <!-- ACCIONES -->

                                <td class="ocean-carga-acciones">

                                    <!-- MODIFICAR -->

                                    <button type="button"
                                            class="btn btn-success"
                                            title="Modificar carga"
                                            data-bs-toggle="modal"
                                            data-bs-target="#modalEditarCarga"
                                            data-id="<c:out value='${cg.id}'/>"
                                            data-atraque="<c:out value='${cg.atraque.id}'/>"
                                            data-cliente="<c:out value='${cg.cliente.id}'/>"
                                            data-descripcion="<c:out value='${cg.descripcion}'/>"
                                            data-peso="<c:out value='${cg.peso}'/>"
                                            data-unidad_medida="<c:out value='${cg.unidad_medida}'/>"
                                            data-tipo="<c:out value='${cg.tipo}'/>">

                                        <i class="fa-solid fa-pen-to-square"></i>

                                    </button>

                                    <!-- ELIMINAR -->

                                    <form action="carga"
                                          method="post"
                                          class="d-inline ocean-form-eliminar"
                                          data-confirmacion="¿Está seguro de eliminar esta carga?">

                                        <input type="hidden"
                                               name="id"
                                               value="<c:out value='${cg.id}'/>">

                                        <button type="submit"
                                                name="eliminar"
                                                value="1"
                                                class="btn btn-danger"
                                                title="Eliminar carga">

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

        <c:if test="${empty DatosCarga}">

            <p class="ocean-empty-message mt-3">
                No se encontraron cargas registradas.
            </p>

        </c:if>

    </main>


    <!-- ==========================================
         MODAL: REGISTRAR CARGA
         ========================================== -->

    <div class="modal fade ocean-modal-nuevo"
         id="modalNuevaCarga"
         tabindex="-1"
         aria-labelledby="tituloNuevaCarga"
         aria-hidden="true">

        <div class="modal-dialog modal-dialog-centered
                    modal-dialog-scrollable">

            <div class="modal-content ocean-modal">

                <!-- ENCABEZADO -->

                <div class="modal-header">

                    <h5 class="modal-title"
                        id="tituloNuevaCarga">

                        <i class="fa-solid fa-boxes-stacked"></i>
                        Registrar carga

                    </h5>

                    <button type="button"
                            class="btn-close btn-close-white"
                            data-bs-dismiss="modal"
                            aria-label="Cerrar"></button>

                </div>

                <!-- FORMULARIO -->

                <form action="carga" method="post">

                    <div class="modal-body">

                        <!-- ATRAQUE -->

                        <div class="mb-3">

                            <label for="nuevoAtraqueCarga"
                                   class="form-label">
                                Atraque
                            </label>

                            <select id="nuevoAtraqueCarga"
                                    name="atraque"
                                    class="form-select"
                                    required>

                                <option value="">
                                    Seleccione un atraque
                                </option>

                                <c:forEach var="a"
                                           items="${DatosAtraque}">

                                    <option value="<c:out value='${a.id}'/>">

                                        Atraque #<c:out value="${a.id}"/>
                                        - <c:out value="${a.barco.nombre}"/>
                                        - <c:out value="${a.estado}"/>

                                    </option>

                                </c:forEach>

                            </select>

                        </div>

                        <!-- CLIENTE -->

                        <div class="mb-3">

                            <label for="nuevoClienteCarga"
                                   class="form-label">
                                Cliente
                            </label>

                            <select id="nuevoClienteCarga"
                                    name="cliente"
                                    class="form-select"
                                    required>

                                <option value="">
                                    Seleccione un cliente
                                </option>

                                <c:forEach var="cl"
                                           items="${DatosCliente}">

                                    <option value="<c:out value='${cl.id}'/>">
                                        <c:out value="${cl.nombre}"/>
                                    </option>

                                </c:forEach>

                            </select>

                        </div>

                        <!-- DESCRIPCIÓN -->

                        <div class="mb-3">

                            <label for="nuevaDescripcionCarga"
                                   class="form-label">
                                Descripción
                            </label>

                            <textarea id="nuevaDescripcionCarga"
                                      name="descripcion"
                                      class="form-control"
                                      rows="3"
                                      placeholder="Descripción de la mercancía"
                                      required></textarea>

                        </div>

                        <!-- PESO -->

                        <div class="mb-3">

                            <label for="nuevoPesoCarga"
                                   class="form-label">
                                Peso de la carga
                            </label>

                            <input type="number"
                                   id="nuevoPesoCarga"
                                   name="peso"
                                   class="form-control"
                                   placeholder="0.00"
                                   min="0.01"
                                   max="9999999999.99"
                                   step="0.01"
                                   required>

                            <small class="ocean-carga-ayuda">
                                Ingrese un peso mayor que cero.
                            </small>

                        </div>

                        <!-- UNIDAD DE MEDIDA -->

                        <div class="mb-3">

                            <label for="nuevaUnidadCarga"
                                   class="form-label">
                                Unidad de medida
                            </label>

                            <select id="nuevaUnidadCarga"
                                    name="unidad_medida"
                                    class="form-select"
                                    required>

                                <option value="kg">
                                    Kilogramos (kg)
                                </option>

                                <option value="t">
                                    Toneladas métricas (t)
                                </option>

                                <option value="lb">
                                    Libras (lb)
                                </option>

                            </select>

                        </div>

                        <!-- TIPO -->

                        <div class="mb-3">

                            <label for="nuevoTipoCarga"
                                   class="form-label">
                                Tipo de carga
                            </label>

                            <input type="text"
                                   id="nuevoTipoCarga"
                                   name="tipo"
                                   class="form-control"
                                   placeholder="Tipo de mercancía"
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
                            Guardar carga

                        </button>

                    </div>

                </form>

            </div>

        </div>

    </div>


    <!-- ==========================================
         MODAL: MODIFICAR CARGA
         ========================================== -->

    <div class="modal fade ocean-modal-editar"
         id="modalEditarCarga"
         tabindex="-1"
         aria-labelledby="tituloEditarCarga"
         aria-hidden="true">

        <div class="modal-dialog modal-dialog-centered
                    modal-dialog-scrollable">

            <div class="modal-content ocean-modal">

                <!-- ENCABEZADO -->

                <div class="modal-header">

                    <h5 class="modal-title"
                        id="tituloEditarCarga">

                        <i class="fa-solid fa-pen-to-square"></i>
                        Modificar carga

                    </h5>

                    <button type="button"
                            class="btn-close btn-close-white"
                            data-bs-dismiss="modal"
                            aria-label="Cerrar"></button>

                </div>

                <!-- FORMULARIO -->

                <form action="carga" method="post">

                    <!-- ID DE LA CARGA -->

                    <input type="hidden"
                           name="id">

                    <div class="modal-body">

                        <!-- ATRAQUE -->

                        <div class="mb-3">

                            <label for="editarAtraqueCarga"
                                   class="form-label">
                                Atraque
                            </label>

                            <select id="editarAtraqueCarga"
                                    name="atraque"
                                    class="form-select"
                                    required>

                                <option value="">
                                    Seleccione un atraque
                                </option>

                                <c:forEach var="a"
                                           items="${DatosAtraque}">

                                    <option value="<c:out value='${a.id}'/>">

                                        Atraque #<c:out value="${a.id}"/>
                                        - <c:out value="${a.barco.nombre}"/>
                                        - <c:out value="${a.estado}"/>

                                    </option>

                                </c:forEach>

                            </select>

                        </div>

                        <!-- CLIENTE -->

                        <div class="mb-3">

                            <label for="editarClienteCarga"
                                   class="form-label">
                                Cliente
                            </label>

                            <select id="editarClienteCarga"
                                    name="cliente"
                                    class="form-select"
                                    required>

                                <option value="">
                                    Seleccione un cliente
                                </option>

                                <c:forEach var="cl"
                                           items="${DatosCliente}">

                                    <option value="<c:out value='${cl.id}'/>">
                                        <c:out value="${cl.nombre}"/>
                                    </option>

                                </c:forEach>

                            </select>

                        </div>

                        <!-- DESCRIPCIÓN -->

                        <div class="mb-3">

                            <label for="editarDescripcionCarga"
                                   class="form-label">
                                Descripción
                            </label>

                            <textarea id="editarDescripcionCarga"
                                      name="descripcion"
                                      class="form-control"
                                      rows="3"
                                      required></textarea>

                        </div>

                        <!-- PESO -->

                        <div class="mb-3">

                            <label for="editarPesoCarga"
                                   class="form-label">
                                Peso de la carga
                            </label>

                            <input type="number"
                                   id="editarPesoCarga"
                                   name="peso"
                                   class="form-control"
                                   min="0.01"
                                   max="9999999999.99"
                                   step="0.01"
                                   required>

                        </div>

                        <!-- UNIDAD DE MEDIDA -->

                        <div class="mb-3">

                            <label for="editarUnidadCarga"
                                   class="form-label">
                                Unidad de medida
                            </label>

                            <select id="editarUnidadCarga"
                                    name="unidad_medida"
                                    class="form-select"
                                    required>

                                <option value="kg">
                                    Kilogramos (kg)
                                </option>

                                <option value="t">
                                    Toneladas métricas (t)
                                </option>

                                <option value="lb">
                                    Libras (lb)
                                </option>

                            </select>

                        </div>

                        <!-- TIPO -->

                        <div class="mb-3">

                            <label for="editarTipoCarga"
                                   class="form-label">
                                Tipo de carga
                            </label>

                            <input type="text"
                                   id="editarTipoCarga"
                                   name="tipo"
                                   class="form-control"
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


    <!-- JAVASCRIPT -->

    <script src="resources/js/bootstrap.bundle.min.js"></script>
    <script src="resources/js/pagination.js"></script>
    <script src="resources/js/modales.js"></script>

    <script>
        iniciarPaginacion("tablaCargas", 20);
    </script>

</body>
</html>
