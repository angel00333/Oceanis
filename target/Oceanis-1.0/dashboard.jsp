<%-- 
    Document   : dashboard
    Created on : 18 nov 2026, 11:31:06 a. m.
    Author     : a503o
--%>


<%--
    Document : dashboard.jsp
    Project  : Oceanis System
    Dashboard operativo con filtros y gráfico anual
--%>

<%@page import="java.util.*"%>
<%@page import="java.time.*"%>
<%@page import="java.time.temporal.TemporalAdjusters"%>
<%@page import="java.time.format.DateTimeFormatter"%>
<%@page import="java.math.BigDecimal"%>
<%@page import="java.math.RoundingMode"%>
<%@page import="com.aqua.oceanis.models.*"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>

<%
    // ==========================================
    // VALIDAR SESIÓN
    // ==========================================

    HttpSession sesion = request.getSession(false);

    if (sesion == null
            || sesion.getAttribute("sesion") == null
            || !(sesion.getAttribute("idusuario") instanceof Integer)) {

        response.sendRedirect(
                request.getContextPath() + "/login.jsp"
        );
        return;
    }

    // ==========================================
    // VALIDAR ADMINISTRADOR
    // ==========================================

    if (!"administrador".equals(sesion.getAttribute("rol"))) {

        response.sendError(
                HttpServletResponse.SC_FORBIDDEN,
                "No tiene permisos para acceder al Dashboard."
        );
        return;
    }

    // ==========================================
    // EVITAR CACHÉ
    // ==========================================

    response.setHeader(
            "Cache-Control",
            "no-store, no-cache, must-revalidate"
    );

    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);

    // ==========================================
    // FILTROS
    // ==========================================

    LocalDate hoy = LocalDate.now();

    String periodo = request.getParameter("periodo");

    if (periodo == null
            || !Arrays.asList(
                    "dia", "semana", "mes", "anio"
            ).contains(periodo)) {

        periodo = "mes";
    }

    LocalDate fechaSeleccionada = hoy;

    String fechaParametro = request.getParameter("fecha");

    if (fechaParametro != null
            && !fechaParametro.trim().isEmpty()) {

        try {

            fechaSeleccionada = LocalDate.parse(
                    fechaParametro
            );

        } catch (Exception ex) {

            fechaSeleccionada = hoy;
        }
    }

    int anioSeleccionado = fechaSeleccionada.getYear();

    String anioParametro = request.getParameter("anio");

    if (anioParametro != null) {

        try {

            int anioSolicitado = Integer.parseInt(
                    anioParametro
            );

            if (anioSolicitado >= 2000
                    && anioSolicitado <= 2100) {

                anioSeleccionado = anioSolicitado;
            }

        } catch (NumberFormatException ex) {
            // Se conserva el año de la fecha.
        }
    }

    // ==========================================
    // CALCULAR RANGO DEL PERÍODO
    // ==========================================

    LocalDate inicio;
    LocalDate finExclusivo;

    String nombrePeriodo;

    switch (periodo) {

        case "dia":

            inicio = fechaSeleccionada;
            finExclusivo = inicio.plusDays(1);

            nombrePeriodo = "Operaciones del día";
            break;

        case "semana":

            inicio = fechaSeleccionada.with(
                    java.time.DayOfWeek.MONDAY
            );

            finExclusivo = inicio.plusWeeks(1);

            nombrePeriodo = "Operaciones de la semana";
            break;

        case "anio":

            inicio = LocalDate.of(
                    anioSeleccionado, 1, 1
            );

            finExclusivo = inicio.plusYears(1);

            nombrePeriodo = "Operaciones del año";
            break;

        case "mes":
        default:

            inicio = fechaSeleccionada.withDayOfMonth(1);

            finExclusivo = inicio.plusMonths(1);

            nombrePeriodo = "Operaciones del mes";
            break;
    }

    LocalDate finVisible = finExclusivo.minusDays(1);

    DateTimeFormatter formatoFecha =
            DateTimeFormatter.ofPattern("dd/MM/yyyy");

    DateTimeFormatter formatoFechaHora =
            DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");

    String textoRango =
            inicio.format(formatoFecha)
            + " - "
            + finVisible.format(formatoFecha);

    // ==========================================
    // INSTANCIAR DAO EXISTENTES
    // ==========================================

    PuertoDAO puertoDAO = new PuertoDAO();
    MuelleDAO muelleDAO = new MuelleDAO();
    BarcoDAO barcoDAO = new BarcoDAO();
    ClienteDAO clienteDAO = new ClienteDAO();
    AtraqueDAO atraqueDAO = new AtraqueDAO();
    CargaDAO cargaDAO = new CargaDAO();

    // ==========================================
    // OBTENER DATOS
    // ==========================================

    List<Puerto> puertos = puertoDAO.MostrarPuertos();
    List<Muelle> muelles = muelleDAO.MostrarMuelles();
    List<Barco> barcos = barcoDAO.MostrarBarcos();
    List<Cliente> clientes = clienteDAO.MostrarClientes();
    List<Atraque> atraques = atraqueDAO.MostrarAtraques();
    List<Carga> cargas = cargaDAO.MostrarCargas();

    // ==========================================
    // INDICADORES GENERALES ACTUALES
    // ==========================================

    int totalPuertos = puertos.size();
    int totalMuelles = muelles.size();
    int totalBarcos = barcos.size();
    int totalClientes = clientes.size();

    int disponibles = 0;
    int ocupados = 0;
    int mantenimiento = 0;
    int fueraServicio = 0;

    for (Muelle m : muelles) {

        if ("Disponible".equalsIgnoreCase(m.getEstado())) {
            disponibles++;

        } else if ("Ocupado".equalsIgnoreCase(m.getEstado())) {
            ocupados++;

        } else if ("En Mantenimiento".equalsIgnoreCase(m.getEstado())) {
            mantenimiento++;

        } else if ("Fuera de Servicio".equalsIgnoreCase(m.getEstado())) {
            fueraServicio++;
        }
    }

    // ==========================================
    // DATOS PARA GRÁFICO LINEAL ANUAL
    // ==========================================

    int[] atraquesPorMes = new int[12];
    int[] cargasPorMes = new int[12];

    // IDs de atraques del período y del año
    Set<Integer> idsAtraquesPeriodo = new HashSet<>();
    Map<Integer, LocalDate> fechasAtraque =
            new HashMap<>();

    // Evitar contar varias veces un mismo barco
    Set<Integer> barcosAtendidos = new HashSet<>();

    int totalAtraquesPeriodo = 0;
    int programados = 0;
    int enOperacion = 0;
    int finalizados = 0;

    List<Atraque> atraquesFiltrados = new ArrayList<>();

    // ==========================================
    // PROCESAR ATRAQUES
    // ==========================================

    for (Atraque a : atraques) {

        if (a.getFecha_llegada() == null) {
            continue;
        }

        LocalDate fechaLlegada =
                a.getFecha_llegada().toLocalDate();

        fechasAtraque.put(
                a.getId(),
                fechaLlegada
        );

        // GRÁFICO ANUAL

        if (fechaLlegada.getYear() == anioSeleccionado) {

            int indiceMes = fechaLlegada.getMonthValue() - 1;

            atraquesPorMes[indiceMes]++;
        }

        // FILTRO SELECCIONADO

        if (!fechaLlegada.isBefore(inicio)
                && fechaLlegada.isBefore(finExclusivo)) {

            atraquesFiltrados.add(a);

            idsAtraquesPeriodo.add(a.getId());

            totalAtraquesPeriodo++;

            if (a.getBarco() != null) {
                barcosAtendidos.add(a.getBarco().getId());
            }

            if ("Programado".equalsIgnoreCase(a.getEstado())) {

                programados++;

            } else if ("En Operación".equalsIgnoreCase(a.getEstado())) {

                enOperacion++;

            } else if ("Finalizado".equalsIgnoreCase(a.getEstado())) {

                finalizados++;
            }
        }
    }

    int totalBarcosAtendidos = barcosAtendidos.size();

    // ==========================================
    // PROCESAR CARGAS
    // ==========================================

    int totalCargasPeriodo = 0;
    int cargasSinUnidad = 0;

    BigDecimal pesoTotalToneladas = BigDecimal.ZERO;

    BigDecimal factorKg = new BigDecimal("0.001");

    BigDecimal factorLb =
            new BigDecimal("0.00045359237");

    for (Carga carga : cargas) {

        if (carga.getAtraque() == null) {
            continue;
        }

        int idAtraque = carga.getAtraque().getId();

        LocalDate fechaLlegada =
                fechasAtraque.get(idAtraque);

        if (fechaLlegada == null) {
            continue;
        }

        // GRÁFICO ANUAL

        if (fechaLlegada.getYear() == anioSeleccionado) {

            int indiceMes = fechaLlegada.getMonthValue() - 1;

            cargasPorMes[indiceMes]++;
        }

        // CARGAS DEL PERÍODO SELECCIONADO

        if (!idsAtraquesPeriodo.contains(idAtraque)) {
            continue;
        }

        totalCargasPeriodo++;

        BigDecimal peso = carga.getPeso();
        String unidad = carga.getUnidad_medida();

        if (peso == null || unidad == null) {

            cargasSinUnidad++;
            continue;
        }

        unidad = unidad.trim();

        BigDecimal pesoConvertido;

        switch (unidad) {

            case "kg":

                pesoConvertido = peso.multiply(factorKg);
                break;

            case "t":

                pesoConvertido = peso;
                break;

            case "lb":

                pesoConvertido = peso.multiply(factorLb);
                break;

            default:

                cargasSinUnidad++;
                continue;
        }

        pesoTotalToneladas =
                pesoTotalToneladas.add(pesoConvertido);
    }

    pesoTotalToneladas = pesoTotalToneladas.setScale(
            2,
            RoundingMode.HALF_UP
    );

    // ==========================================
    // PORCENTAJES DEL ESTADO ACTUAL DE MUELLES
    // ==========================================

    int porcentajeDisponibles = totalMuelles > 0
            ? (int) Math.round(
                    disponibles * 100.0 / totalMuelles
            ) : 0;

    int porcentajeOcupados = totalMuelles > 0
            ? (int) Math.round(
                    ocupados * 100.0 / totalMuelles
            ) : 0;

    int porcentajeMantenimiento = totalMuelles > 0
            ? (int) Math.round(
                    mantenimiento * 100.0 / totalMuelles
            ) : 0;

    int porcentajeFuera = totalMuelles > 0
            ? (int) Math.round(
                    fueraServicio * 100.0 / totalMuelles
            ) : 0;

    // ==========================================
    // COMPARAR ACTIVIDAD MENSUAL
    // ==========================================

    int totalAtraquesAnio = 0;
    int totalCargasAnio = 0;

    int mesMayorActividad = 0;
    int mayorCantidad = 0;

    for (int i = 0; i < 12; i++) {

        totalAtraquesAnio += atraquesPorMes[i];
        totalCargasAnio += cargasPorMes[i];

        if (atraquesPorMes[i] > mayorCantidad) {

            mayorCantidad = atraquesPorMes[i];
            mesMayorActividad = i + 1;
        }
    }

    String[] nombresMeses = {
        "Enero", "Febrero", "Marzo", "Abril",
        "Mayo", "Junio", "Julio", "Agosto",
        "Septiembre", "Octubre",
        "Noviembre", "Diciembre"
    };

    String mesMasActivo = mayorCantidad > 0
            ? nombresMeses[mesMayorActividad - 1]
            : "Sin operaciones";

    // ==========================================
    // ORDENAR ATRAQUES DEL PERÍODO
    // ==========================================

    atraquesFiltrados.sort(
            Comparator.comparing(
                    Atraque::getFecha_llegada
            ).reversed()
    );

    request.setAttribute(
            "listaAtraquesDashboard",
            atraquesFiltrados
    );
%>

<!DOCTYPE html>
<html lang="es">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Dashboard Operativo - Oceanis System</title>

    <link href="resources/css/bootstrap.min.css"
          rel="stylesheet">

    <link href="resources/fontawesome/css/all.css"
          rel="stylesheet">

    <link href="resources/css/Oceanis_dark.css"
          rel="stylesheet">

</head>

<body class="ocean-dashboard-page">

    <jsp:include page="resources/components/navbar.jsp"/>

    <main class="ocean-dashboard-container">

        <!-- =====================================
             ENCABEZADO
             ===================================== -->

        <section class="ocean-dashboard-header">

            <div>

                <p class="ocean-dashboard-label">
                    OCEANIS SYSTEM / ADMINISTRACIÓN
                </p>

                <h1>Panel de Control Operativo</h1>

                <p>
                    Monitoreo de atraques, embarcaciones,
                    movimiento de cargas y capacidad portuaria.
                </p>

            </div>

            <div class="ocean-dashboard-role">

                <i class="fa-solid fa-user-shield"></i>
                Administrador

            </div>

        </section>

        <!-- =====================================
             FILTROS DE OPERABILIDAD
             ===================================== -->

        <section class="ocean-dashboard-panel ocean-dashboard-filtros">

            <div class="ocean-panel-header">

                <h2>
                    <i class="fa-solid fa-filter"></i>
                    Filtros de operabilidad
                </h2>

                <i class="fa-solid fa-calendar-days"></i>

            </div>

            <form action="dashboard.jsp"
                  method="get"
                  class="ocean-filtros-form">

                <div class="ocean-filtro-campo">

                    <label for="periodo">
                        Visualizar por
                    </label>

                    <select id="periodo"
                            name="periodo"
                            class="form-select">

                        <option value="dia"
                                <%= "dia".equals(periodo)
                                        ? "selected" : "" %>>
                            Día
                        </option>

                        <option value="semana"
                                <%= "semana".equals(periodo)
                                        ? "selected" : "" %>>
                            Semana
                        </option>

                        <option value="mes"
                                <%= "mes".equals(periodo)
                                        ? "selected" : "" %>>
                            Mes
                        </option>

                        <option value="anio"
                                <%= "anio".equals(periodo)
                                        ? "selected" : "" %>>
                            Año
                        </option>

                    </select>

                </div>

                <div class="ocean-filtro-campo">

                    <label for="fecha">
                        Fecha de referencia
                    </label>

                    <input type="date"
                           id="fecha"
                           name="fecha"
                           class="form-control"
                           value="<%=fechaSeleccionada%>">

                </div>

                <div class="ocean-filtro-campo">

                    <label for="anio">
                        Año del gráfico
                    </label>

                    <input type="number"
                           id="anio"
                           name="anio"
                           class="form-control"
                           min="2000"
                           max="2100"
                           value="<%=anioSeleccionado%>"
                           required>

                </div>

                <div class="ocean-filtro-acciones">

                    <button type="submit"
                            class="btn btn-primary">

                        <i class="fa-solid fa-magnifying-glass"></i>
                        Consultar

                    </button>

                    <a href="dashboard.jsp"
                       class="btn btn-secondary">

                        <i class="fa-solid fa-rotate-left"></i>
                        Restablecer

                    </a>

                </div>

            </form>

            <div class="ocean-periodo-info">

                <i class="fa-solid fa-calendar-check"></i>

                <span>
                    <strong><%=nombrePeriodo%></strong>
                    &nbsp;|&nbsp;
                    <%=textoRango%>
                </span>

            </div>

        </section>

        <!-- =====================================
             INDICADORES DEL PERÍODO
             ===================================== -->

        <section class="ocean-dashboard-stats">

            <article class="ocean-stat-card">

                <div class="ocean-stat-top">

                    <span>Atraques del período</span>

                    <i class="fa-solid fa-anchor"></i>

                </div>

                <h2><%=totalAtraquesPeriodo%></h2>

                <p>Operaciones registradas</p>

            </article>

            <article class="ocean-stat-card">

                <div class="ocean-stat-top">

                    <span>Cargas del período</span>

                    <i class="fa-solid fa-boxes-stacked"></i>

                </div>

                <h2><%=totalCargasPeriodo%></h2>

                <p>Movimientos de mercancías</p>

            </article>

            <article class="ocean-stat-card">

                <div class="ocean-stat-top">

                    <span>Barcos atendidos</span>

                    <i class="fa-solid fa-ship"></i>

                </div>

                <h2><%=totalBarcosAtendidos%></h2>

                <p>Embarcaciones distintas en el período</p>

            </article>

            <article class="ocean-stat-card">

                <div class="ocean-stat-top">

                    <span>Carga movilizada</span>

                    <i class="fa-solid fa-weight-hanging"></i>

                </div>

                <h2 class="ocean-peso-total">
                    <%=pesoTotalToneladas%>
                    <small>t</small>
                </h2>

                <p>Toneladas métricas equivalentes</p>

            </article>

        </section>

        <c:if test="<%=cargasSinUnidad > 0%>">

            <div class="alert alert-warning">

                <i class="fa-solid fa-triangle-exclamation"></i>

                Hay <%=cargasSinUnidad%> cargas cuyo peso
                no pudo convertirse por falta de una unidad válida.

            </div>

        </c:if>

        <!-- =====================================
             GRÁFICO DE EVOLUCIÓN MENSUAL
             ===================================== -->

        <section class="ocean-dashboard-panel ocean-grafico-panel">

            <div class="ocean-panel-header">

                <h2>
                    <i class="fa-solid fa-chart-line"></i>
                    Evolución mensual de operaciones
                </h2>

                <span class="ocean-grafico-anio">
                    <%=anioSeleccionado%>
                </span>

            </div>

            <p class="ocean-panel-description">

                Comparación de atraques y cargas registrados
                desde enero hasta diciembre del año seleccionado.

            </p>

            <div class="ocean-grafico-leyenda">

                <span>
                    <i class="ocean-leyenda-atraques"></i>
                    Atraques
                </span>

                <span>
                    <i class="ocean-leyenda-cargas"></i>
                    Cargas
                </span>

            </div>

            <div class="ocean-grafico-contenedor">

                <canvas id="graficoOperaciones"
                        role="img"
                        aria-label="Gráfico lineal de atraques y cargas mensuales">
                </canvas>

            </div>

            <div class="ocean-grafico-resumen">

                <article>

                    <span>Atraques del año</span>

                    <strong><%=totalAtraquesAnio%></strong>

                </article>

                <article>

                    <span>Cargas del año</span>

                    <strong><%=totalCargasAnio%></strong>

                </article>

                <article>

                    <span>Mes con más atraques</span>

                    <strong><%=mesMasActivo%></strong>

                </article>

            </div>

        </section>

        <!-- =====================================
             ESTADOS DE OPERACIÓN
             ===================================== -->

        <section class="ocean-dashboard-summary">

            <!-- ESTADO ACTUAL DE MUELLES -->

            <article class="ocean-dashboard-panel">

                <div class="ocean-panel-header">

                    <h2>Estado actual de los muelles</h2>

                    <i class="fa-solid fa-chart-simple"></i>

                </div>

                <p class="ocean-panel-description">
                    Disponibilidad registrada actualmente.
                    No depende del filtro de fechas.
                </p>

                <div class="ocean-status-list">

                    <div class="ocean-status-item">

                        <div class="ocean-status-heading">
                            <span>Disponibles</span>
                            <strong><%=disponibles%></strong>
                        </div>

                        <progress class="ocean-progress disponible"
                                  value="<%=disponibles%>"
                                  max="<%=Math.max(totalMuelles, 1)%>">
                        </progress>

                        <small><%=porcentajeDisponibles%>%</small>

                    </div>

                    <div class="ocean-status-item">

                        <div class="ocean-status-heading">
                            <span>Ocupados</span>
                            <strong><%=ocupados%></strong>
                        </div>

                        <progress class="ocean-progress ocupado"
                                  value="<%=ocupados%>"
                                  max="<%=Math.max(totalMuelles, 1)%>">
                        </progress>

                        <small><%=porcentajeOcupados%>%</small>

                    </div>

                    <div class="ocean-status-item">

                        <div class="ocean-status-heading">
                            <span>En mantenimiento</span>
                            <strong><%=mantenimiento%></strong>
                        </div>

                        <progress class="ocean-progress mantenimiento"
                                  value="<%=mantenimiento%>"
                                  max="<%=Math.max(totalMuelles, 1)%>">
                        </progress>

                        <small><%=porcentajeMantenimiento%>%</small>

                    </div>

                    <div class="ocean-status-item">

                        <div class="ocean-status-heading">
                            <span>Fuera de servicio</span>
                            <strong><%=fueraServicio%></strong>
                        </div>

                        <progress class="ocean-progress fuera-servicio"
                                  value="<%=fueraServicio%>"
                                  max="<%=Math.max(totalMuelles, 1)%>">
                        </progress>

                        <small><%=porcentajeFuera%>%</small>

                    </div>

                </div>

            </article>

            <!-- ESTADOS DE ATRAQUES DEL PERÍODO -->

            <article class="ocean-dashboard-panel">

                <div class="ocean-panel-header">

                    <h2>Operaciones de atraque</h2>

                    <i class="fa-solid fa-clipboard-list"></i>

                </div>

                <p class="ocean-panel-description">

                    Estado actual de los atraques cuya llegada
                    corresponde al período seleccionado.

                </p>

                <div class="ocean-operation-list">

                    <div class="ocean-operation-item">

                        <div>
                            <i class="fa-solid fa-clock ocean-programado"></i>
                            <span>Programados</span>
                        </div>

                        <strong><%=programados%></strong>

                    </div>

                    <div class="ocean-operation-item">

                        <div>
                            <i class="fa-solid fa-ship ocean-operacion"></i>
                            <span>En operación</span>
                        </div>

                        <strong><%=enOperacion%></strong>

                    </div>

                    <div class="ocean-operation-item">

                        <div>
                            <i class="fa-solid fa-circle-check ocean-finalizado"></i>
                            <span>Finalizados</span>
                        </div>

                        <strong><%=finalizados%></strong>

                    </div>

                </div>

                <div class="ocean-operation-total">

                    <span>Total de atraques del período</span>

                    <strong><%=totalAtraquesPeriodo%></strong>

                </div>

            </article>

        </section>

        <!-- =====================================
             INDICADORES DE CAPACIDAD
             ===================================== -->

        <section class="ocean-dashboard-secondary">

            <article class="ocean-mini-stat">

                <div class="ocean-mini-icon">
                    <i class="fa-solid fa-building"></i>
                </div>

                <div>
                    <span>Puertos activos</span>
                    <h3><%=totalPuertos%></h3>
                </div>

            </article>

            <article class="ocean-mini-stat">

                <div class="ocean-mini-icon">
                    <i class="fa-solid fa-anchor"></i>
                </div>

                <div>
                    <span>Muelles activos</span>
                    <h3><%=totalMuelles%></h3>
                </div>

            </article>

            <article class="ocean-mini-stat">

                <div class="ocean-mini-icon">
                    <i class="fa-solid fa-users"></i>
                </div>

                <div>
                    <span>Clientes activos</span>
                    <h3><%=totalClientes%></h3>
                </div>

            </article>

            <article class="ocean-mini-stat">

                <div class="ocean-mini-icon">
                    <i class="fa-solid fa-ship"></i>
                </div>

                <div>
                    <span>Barcos registrados</span>
                    <h3><%=totalBarcos%></h3>
                </div>

            </article>

        </section>

        <!-- =====================================
             ÚLTIMOS ATRAQUES DEL PERÍODO
             ===================================== -->

        <section class="ocean-dashboard-panel ocean-dashboard-table">

            <div class="ocean-panel-header">

                <h2>Atraques del período</h2>

                <i class="fa-solid fa-list"></i>

            </div>

            <p class="ocean-panel-description">

                Últimos ocho atraques según la fecha de llegada,
                dentro del período consultado.

            </p>

            <div class="ocean-table-responsive">

                <table class="ocean-table ocean-table-striped ocean-table-hover">

                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>EMBARCACIÓN</th>
                            <th>MUELLE</th>
                            <th>FECHA DE LLEGADA</th>
                            <th>ESTADO</th>
                        </tr>
                    </thead>

                    <tbody>

                        <c:forEach var="a"
                                   items="${listaAtraquesDashboard}"
                                   begin="0"
                                   end="7">

                            <tr>

                                <td>
                                    <c:out value="${a.id}"/>
                                </td>

                                <td>
                                    <c:out value="${a.barco.nombre}"
                                           default="Sin barco"/>
                                </td>

                                <td>
                                    <c:out value="${a.muelle.nombre}"
                                           default="Sin muelle"/>
                                </td>

                                <td>
                                    <c:out value="${a.fecha_llegada}"/>
                                </td>

                                <td>
                                    <span class="ocean-dashboard-status">
                                        <c:out value="${a.estado}"/>
                                    </span>
                                </td>

                            </tr>

                        </c:forEach>

                        <c:if test="${empty listaAtraquesDashboard}">

                            <tr>
                                <td colspan="5"
                                    class="text-center">

                                    No existen atraques para el período seleccionado.

                                </td>
                            </tr>

                        </c:if>

                    </tbody>

                </table>

            </div>

        </section>

        <!-- FOOTER -->

        <footer class="ocean-dashboard-footer">

            OCEANIS SYSTEM © 2026
            | Panel de Control Operativo

        </footer>

    </main>

    <script src="resources/js/bootstrap.bundle.min.js"></script>

    <!-- =====================================
         GRÁFICO LINEAL SIN ARCHIVO JS EXTERNO
         ===================================== -->

    <script>

        document.addEventListener("DOMContentLoaded", function () {

            const canvas = document.getElementById(
                "graficoOperaciones"
            );

            if (!canvas) return;

            const meses = [
                "Ene", "Feb", "Mar", "Abr",
                "May", "Jun", "Jul", "Ago",
                "Sep", "Oct", "Nov", "Dic"
            ];

            // DATOS REALES OBTENIDOS DEL JSP

            const atraques = [
                <% for (int i = 0; i < 12; i++) { %>
                    <%=atraquesPorMes[i]%><%=i < 11 ? "," : ""%>
                <% } %>
            ];

            const cargas = [
                <% for (int i = 0; i < 12; i++) { %>
                    <%=cargasPorMes[i]%><%=i < 11 ? "," : ""%>
                <% } %>
            ];

            const contexto = canvas.getContext("2d");

            function dibujarGrafico() {

                const contenedor = canvas.parentElement;

                const ancho = contenedor.clientWidth;
                const alto = 320;

                if (ancho <= 0) return;

                const escala = window.devicePixelRatio || 1;

                canvas.width = Math.round(ancho * escala);
                canvas.height = Math.round(alto * escala);

                canvas.style.width = ancho + "px";
                canvas.style.height = alto + "px";

                contexto.setTransform(
                    escala, 0, 0, escala, 0, 0
                );

                contexto.clearRect(0, 0, ancho, alto);

                const margen = {
                    arriba: 25,
                    derecha: 20,
                    abajo: 45,
                    izquierda: 48
                };

                const areaAncho =
                    ancho - margen.izquierda - margen.derecha;

                const areaAlto =
                    alto - margen.arriba - margen.abajo;

                if (areaAncho <= 0 || areaAlto <= 0) return;

                const maxDato = Math.max(
                    1,
                    ...atraques,
                    ...cargas
                );

                const maxEje = Math.max(
                    4,
                    Math.ceil(maxDato / 4) * 4
                );

                const divisiones = 4;

                const obtenerX = function (indice) {

                    return margen.izquierda
                        + (indice / 11) * areaAncho;
                };

                const obtenerY = function (valor) {

                    return margen.arriba
                        + areaAlto
                        - (valor / maxEje) * areaAlto;
                };

                // CUADRÍCULA Y VALORES DEL EJE Y

                contexto.font = "12px Arial";
                contexto.textAlign = "right";
                contexto.textBaseline = "middle";

                for (let i = 0; i <= divisiones; i++) {

                    const valor = (maxEje / divisiones) * i;
                    const y = obtenerY(valor);

                    contexto.beginPath();

                    contexto.strokeStyle = "#334155";
                    contexto.lineWidth = 1;

                    contexto.moveTo(margen.izquierda, y);
                    contexto.lineTo(
                        ancho - margen.derecha,
                        y
                    );

                    contexto.stroke();

                    contexto.fillStyle = "#94A3B8";

                    contexto.fillText(
                        String(Math.round(valor)),
                        margen.izquierda - 10,
                        y
                    );
                }

                // ETIQUETAS DE MESES

                contexto.textAlign = "center";
                contexto.textBaseline = "top";

                meses.forEach(function (mes, indice) {

                    contexto.fillStyle = "#94A3B8";

                    contexto.fillText(
                        mes,
                        obtenerX(indice),
                        alto - margen.abajo + 15
                    );
                });

                // DIBUJAR UNA LÍNEA

                function dibujarLinea(datos, color) {

                    contexto.beginPath();

                    contexto.lineWidth = 3;
                    contexto.strokeStyle = color;
                    contexto.lineJoin = "round";
                    contexto.lineCap = "round";

                    datos.forEach(function (valor, indice) {

                        const x = obtenerX(indice);
                        const y = obtenerY(valor);

                        if (indice === 0) {
                            contexto.moveTo(x, y);
                        } else {
                            contexto.lineTo(x, y);
                        }
                    });

                    contexto.stroke();

                    // PUNTOS

                    datos.forEach(function (valor, indice) {

                        const x = obtenerX(indice);
                        const y = obtenerY(valor);

                        contexto.beginPath();

                        contexto.arc(
                            x, y, 3.5, 0, Math.PI * 2
                        );

                        contexto.fillStyle = color;
                        contexto.fill();

                        contexto.lineWidth = 2;
                        contexto.strokeStyle = "#101B2D";
                        contexto.stroke();
                    });
                }

                // ATRAQUES Y CARGAS

                dibujarLinea(atraques, "#70D7B3");
                dibujarLinea(cargas, "#91B6F4");

            }

            dibujarGrafico();

            window.addEventListener(
                "resize",
                dibujarGrafico
            );

            // =====================================
            // SINCRONIZAR AÑO CON FECHA
            // =====================================

            const selectorFecha =
                document.getElementById("fecha");

            const selectorAnio =
                document.getElementById("anio");

            if (selectorFecha && selectorAnio) {

                selectorFecha.addEventListener(
                    "change",
                    function () {

                        if (this.value) {
                            selectorAnio.value =
                                this.value.substring(0, 4);
                        }
                    }
                );
            }

        });

    </script>

</body>
</html>
