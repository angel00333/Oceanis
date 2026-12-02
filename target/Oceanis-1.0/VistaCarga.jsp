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

    <!-- ESTILOS EXCLUSIVOS DE PAGINACIÓN -->
    <style>
        .ocean-paginacion-compacta {
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 12px;
            margin-top: 20px;
        }

        .ocean-paginacion-resumen {
            color: #98a2ba;
            font-size: 13px;
        }

        .ocean-paginacion-controles {
            display: flex;
            flex-wrap: wrap;
            align-items: center;
            gap: 5px;
        }

        .ocean-paginacion-boton {
            min-width: 36px;
            height: 40px;
            padding: 0 10px;
            border: 1px solid #64708a;
            border-radius: 5px;
            color: #bec7da;
            background-color: transparent;
            cursor: pointer;
            font-size: 13px;
        }

        .ocean-paginacion-boton:hover:not(:disabled) {
            background-color: #28334f;
            color: #fff;
        }

        .ocean-paginacion-boton.activa {
            background-color: #496588;
            border-color: #91a8c9;
            color: #fff;
        }

        .ocean-paginacion-boton:disabled {
            opacity: .5;
            cursor: not-allowed;
        }

        .ocean-paginacion-boton:focus-visible {
            outline: 2px solid #b9d2f6;
            outline-offset: 2px;
        }
    </style>

    <!-- ESTILOS EXCLUSIVOS DE LOS BUSCADORES DE ATRAQUE Y CLIENTE -->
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

            <div id="paginacionCargas"
                 class="ocean-paginacion-compacta"
                 aria-label="Paginación de cargas">
                <span class="ocean-paginacion-resumen" id="resumenPaginacionCargas"></span>
                <nav class="ocean-paginacion-controles"
                     id="controlesPaginacionCargas"
                     aria-label="Páginas de cargas"></nav>
            </div>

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

                            <label for="buscadorNuevoAtraqueCarga"
                                   class="form-label">
                                Atraque
                            </label>

                            <!-- Control visible único: búsqueda + selección -->
                            <div class="ocean-buscador-relacion">
                                <i class="fa-solid fa-magnifying-glass ocean-buscador-icono" aria-hidden="true"></i>
                                <input id="buscadorNuevoAtraqueCarga"
                                       type="text"
                                       class="form-control ocean-buscar-en-select"
                                       data-select-objetivo="nuevoAtraqueCarga"
                                       role="combobox"
                                       aria-label="Buscar atraque"
                                       aria-autocomplete="list"
                                       aria-controls="resultadosNuevoAtraqueCarga"
                                       aria-haspopup="listbox"
                                       aria-expanded="false"
                                       autocomplete="off"
                                       placeholder="Escribe el número de atraque o nombre del barco..."
                                       required>
                                <i class="fa-solid fa-chevron-down ocean-buscador-flecha" aria-hidden="true"></i>
                                <div id="resultadosNuevoAtraqueCarga" class="ocean-resultados-relacion" role="listbox" hidden></div>
                            </div>

                            <!-- Se mantiene el SELECT para modales.js y para enviar el ID original. -->
                            <select id="nuevoAtraqueCarga"
                                    name="atraque"
                                    class="form-select ocean-select-relacion-original"
                                    aria-hidden="true"
                                    tabindex="-1"
                                    hidden>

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

                            <label for="buscadorNuevoClienteCarga"
                                   class="form-label">
                                Cliente
                            </label>

                            <!-- Control visible único: búsqueda + selección -->
                            <div class="ocean-buscador-relacion">
                                <i class="fa-solid fa-magnifying-glass ocean-buscador-icono" aria-hidden="true"></i>
                                <input id="buscadorNuevoClienteCarga"
                                       type="text"
                                       class="form-control ocean-buscar-en-select"
                                       data-select-objetivo="nuevoClienteCarga"
                                       role="combobox"
                                       aria-label="Buscar cliente"
                                       aria-autocomplete="list"
                                       aria-controls="resultadosNuevoClienteCarga"
                                       aria-haspopup="listbox"
                                       aria-expanded="false"
                                       autocomplete="off"
                                       placeholder="Escribe el nombre del cliente..."
                                       required>
                                <i class="fa-solid fa-chevron-down ocean-buscador-flecha" aria-hidden="true"></i>
                                <div id="resultadosNuevoClienteCarga" class="ocean-resultados-relacion" role="listbox" hidden></div>
                            </div>

                            <!-- Se mantiene el SELECT para modales.js y para enviar el ID original. -->
                            <select id="nuevoClienteCarga"
                                    name="cliente"
                                    class="form-select ocean-select-relacion-original"
                                    aria-hidden="true"
                                    tabindex="-1"
                                    hidden>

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

                            <label for="buscadorEditarAtraqueCarga"
                                   class="form-label">
                                Atraque
                            </label>

                            <!-- Control visible único: búsqueda + selección -->
                            <div class="ocean-buscador-relacion">
                                <i class="fa-solid fa-magnifying-glass ocean-buscador-icono" aria-hidden="true"></i>
                                <input id="buscadorEditarAtraqueCarga"
                                       type="text"
                                       class="form-control ocean-buscar-en-select"
                                       data-select-objetivo="editarAtraqueCarga"
                                       role="combobox"
                                       aria-label="Buscar atraque"
                                       aria-autocomplete="list"
                                       aria-controls="resultadosEditarAtraqueCarga"
                                       aria-haspopup="listbox"
                                       aria-expanded="false"
                                       autocomplete="off"
                                       placeholder="Escribe el número de atraque o nombre del barco..."
                                       required>
                                <i class="fa-solid fa-chevron-down ocean-buscador-flecha" aria-hidden="true"></i>
                                <div id="resultadosEditarAtraqueCarga" class="ocean-resultados-relacion" role="listbox" hidden></div>
                            </div>

                            <!-- Se mantiene el SELECT para modales.js y para enviar el ID original. -->
                            <select id="editarAtraqueCarga"
                                    name="atraque"
                                    class="form-select ocean-select-relacion-original"
                                    aria-hidden="true"
                                    tabindex="-1"
                                    hidden>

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

                            <label for="buscadorEditarClienteCarga"
                                   class="form-label">
                                Cliente
                            </label>

                            <!-- Control visible único: búsqueda + selección -->
                            <div class="ocean-buscador-relacion">
                                <i class="fa-solid fa-magnifying-glass ocean-buscador-icono" aria-hidden="true"></i>
                                <input id="buscadorEditarClienteCarga"
                                       type="text"
                                       class="form-control ocean-buscar-en-select"
                                       data-select-objetivo="editarClienteCarga"
                                       role="combobox"
                                       aria-label="Buscar cliente"
                                       aria-autocomplete="list"
                                       aria-controls="resultadosEditarClienteCarga"
                                       aria-haspopup="listbox"
                                       aria-expanded="false"
                                       autocomplete="off"
                                       placeholder="Escribe el nombre del cliente..."
                                       required>
                                <i class="fa-solid fa-chevron-down ocean-buscador-flecha" aria-hidden="true"></i>
                                <div id="resultadosEditarClienteCarga" class="ocean-resultados-relacion" role="listbox" hidden></div>
                            </div>

                            <!-- Se mantiene el SELECT para modales.js y para enviar el ID original. -->
                            <select id="editarClienteCarga"
                                    name="cliente"
                                    class="form-select ocean-select-relacion-original"
                                    aria-hidden="true"
                                    tabindex="-1"
                                    hidden>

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
    <script src="resources/js/modales.js"></script>

    <!-- BUSCADOR INTEGRADO: solo afecta Atraque y Cliente de ambos modales -->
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

    <!-- PAGINACIÓN COMPACTA: MÁXIMO 6 BOTONES NUMÉRICOS -->
    <script>
        function iniciarPaginacion(idTabla, filasPorPagina) {
            const tabla = document.getElementById(idTabla);
            const resumen = document.getElementById("resumenPaginacionCargas");
            const controles = document.getElementById("controlesPaginacionCargas");

            if (!tabla || !tabla.tBodies.length || !resumen || !controles) {
                return;
            }

            const filas = Array.from(tabla.tBodies[0].rows);
            const porPagina = Math.max(1, Math.floor(Number(filasPorPagina) || 20));
            const totalRegistros = filas.length;
            const totalPaginas = Math.ceil(totalRegistros / porPagina);
            const maximoBotones = 6;
            let paginaActual = 1;

            function agregarBoton(etiqueta, paginaDestino, deshabilitado, activo, descripcion) {
                const boton = document.createElement("button");
                boton.type = "button";
                boton.className = "ocean-paginacion-boton" + (activo ? " activa" : "");
                boton.textContent = etiqueta;
                boton.disabled = deshabilitado;
                boton.setAttribute("aria-label", descripcion);

                if (activo) {
                    boton.setAttribute("aria-current", "page");
                }

                boton.addEventListener("click", function () {
                    mostrarPagina(paginaDestino);
                });
                controles.appendChild(boton);
            }

            function mostrarPagina(numero) {
                paginaActual = Math.max(1, Math.min(numero, Math.max(1, totalPaginas)));
                const inicio = (paginaActual - 1) * porPagina;
                const fin = Math.min(inicio + porPagina, totalRegistros);

                filas.forEach(function (fila, indice) {
                    fila.style.display = (indice >= inicio && indice < fin) ? "" : "none";
                });

                resumen.textContent = "Mostrando " + (totalRegistros ? inicio + 1 : 0)
                    + " - " + fin + " de " + totalRegistros + " registros";
                controles.replaceChildren();

                agregarBoton("«", paginaActual - 1, paginaActual <= 1,
                    false, "Página anterior");

                // Desplaza una ventana de hasta seis páginas; no genera todos los botones.
                let primera = Math.max(1, paginaActual - 2);
                let ultima = Math.min(totalPaginas, primera + maximoBotones - 1);
                primera = Math.max(1, ultima - maximoBotones + 1);

                for (let pagina = primera; pagina <= ultima; pagina++) {
                    agregarBoton(String(pagina), pagina, false, pagina === paginaActual,
                        "Ir a la página " + pagina);
                }

                agregarBoton("»", paginaActual + 1, paginaActual >= totalPaginas,
                    false, "Página siguiente");
            }

            mostrarPagina(1);
        }
    </script>

    <script>
        iniciarPaginacion("tablaCargas", 20);
    </script>

</body>
</html>