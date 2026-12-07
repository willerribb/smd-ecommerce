<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="raiz" value="${pageContext.request.contextPath}"/>
<c:set var="titulo" value="Pedidos"/>
<c:set var="menuConta" value="admpedidos"/>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <%@ include file="/WEB-INF/views/fragmentos/head.jspf" %>
</head>
<body>

<div class="iuve-container">
    <%@ include file="/WEB-INF/views/fragmentos/barra.jspf" %>

    <main>
        <h1 class="titulo-pagina">Configurações da conta</h1>
        <div class="conta">
            <%@ include file="/WEB-INF/views/fragmentos/menu-conta.jspf" %>
            <div class="conta-conteudo">
                <%@ include file="/WEB-INF/views/fragmentos/mensagens.jspf" %>
                <section class="painel" aria-labelledby="tituloPedidos">
                    <h2 id="tituloPedidos" class="painel-titulo mb-4">Pedidos</h2>
                    <form action="${raiz}/admin/pedidos" method="get" class="row g-3 align-items-end mb-4">
                        <div class="col-sm-6 col-xl-3">
                            <label for="de" class="form-label">De</label>
                            <input type="date" class="form-control" id="de" name="de" value="<c:out value='${param.de}'/>">
                        </div>
                        <div class="col-sm-6 col-xl-3">
                            <label for="ate" class="form-label">Até</label>
                            <input type="date" class="form-control" id="ate" name="ate" value="<c:out value='${param.ate}'/>">
                        </div>
                        <div class="col-auto">
                            <button type="submit" class="btn btn-escuro px-4 botao-campo">Filtrar</button>
                        </div>
                    </form>

                    <c:choose>
                        <c:when test="${not empty erro}">
                            <div class="alert alert-danger mb-0" role="alert"><c:out value="${erro}"/></div>
                        </c:when>
                        <c:when test="${empty pedidos}">
                            <p class="mb-0">Nenhum pedido encontrado.</p>
                        </c:when>
                        <c:otherwise>
                            <div class="caixa-tabela">
                                <table class="table tabela">
                                    <thead>
                                    <tr>
                                        <th scope="col">Nº</th>
                                        <th scope="col">Cliente</th>
                                        <th scope="col">Data</th>
                                        <th scope="col" class="text-end">Itens</th>
                                        <th scope="col" class="text-end">Total</th>
                                        <th scope="col">Situação</th>
                                        <th scope="col"><span class="visually-hidden">Ações</span></th>
                                    </tr>
                                    </thead>
                                    <tbody>
                                    <c:forEach var="pedido" items="${pedidos}">
                                        <tr>
                                            <td class="fw-semibold">${pedido.id}</td>
                                            <td>
                                                <c:out value="${pedido.usuario.nome}"/>
                                                <div class="small texto-apoio"><c:out value="${pedido.usuario.login}"/></div>
                                            </td>
                                            <td class="text-nowrap">${pedido.data} ${pedido.hora}</td>
                                            <td class="text-end">${pedido.quantidadeItens}</td>
                                            <td class="text-end text-nowrap fw-semibold"><fmt:formatNumber value="${pedido.total}" type="currency"/></td>
                                            <td>
                                                <c:set var="pedidoSituacao" value="${pedido}"/>
                                                <%@ include file="/WEB-INF/views/fragmentos/situacao.jspf" %>
                                            </td>
                                            <td class="text-end">
                                                <a href="${raiz}/admin/pedidos?id=${pedido.id}" class="btn btn-sm btn-contorno">Ver<span class="visually-hidden"> o pedido ${pedido.id}</span></a>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                    </tbody>
                                </table>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </section>
            </div>
        </div>
    </main>
</div>

<%@ include file="/WEB-INF/views/fragmentos/carrinho-lateral.jspf" %>
<%@ include file="/WEB-INF/views/fragmentos/scripts.jspf" %>
</body>
</html>
