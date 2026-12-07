<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="raiz" value="${pageContext.request.contextPath}"/>
<c:set var="titulo" value="Relatórios"/>
<c:set var="menuConta" value="relatorios"/>
<c:set var="atual" value='aria-current="page"'/>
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
                <section class="painel" aria-labelledby="tituloRelatorios">
                    <h2 id="tituloRelatorios" class="painel-titulo mb-4">Relatórios</h2>
                    <nav class="segmentado nav mb-4" aria-label="Tipo de relatório">
                        <a class="nav-link" href="${raiz}/admin/relatorios" ${tipo == 'clientes' ? atual : ''}>Compras por cliente</a>
                        <a class="nav-link" href="${raiz}/admin/relatorios?tipo=estoque" ${tipo == 'estoque' ? atual : ''}>Produtos sem estoque</a>
                        <a class="nav-link" href="${raiz}/admin/relatorios?tipo=dias" ${tipo == 'dias' ? atual : ''}>Valor recebido por dia</a>
                    </nav>

                    <c:choose>
                        <c:when test="${tipo == 'estoque'}">
                            <div class="mb-4">
                                <a href="${raiz}/admin/relatorios?tipo=estoque&amp;formato=pdf" class="btn btn-contorno botao-campo" title="Baixar PDF">
                                    <i class="ph ph-download-simple fs-5" aria-hidden="true"></i><span class="visually-hidden">Baixar PDF</span></a>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <form action="${raiz}/admin/relatorios" method="get" class="row g-3 align-items-end mb-4">
                                <input type="hidden" name="tipo" value="${tipo}">
                                <div class="col-sm-6 col-xl-3">
                                    <label for="de" class="form-label">De</label>
                                    <input type="date" class="form-control" id="de" name="de" value="${de}" required>
                                </div>
                                <div class="col-sm-6 col-xl-3">
                                    <label for="ate" class="form-label">Até</label>
                                    <input type="date" class="form-control" id="ate" name="ate" value="${ate}" required>
                                </div>
                                <div class="col-auto">
                                    <button type="submit" class="btn btn-escuro px-4 botao-campo">Filtrar</button>
                                </div>
                                <div class="col-auto">
                                    <button type="submit" name="formato" value="pdf" class="btn btn-contorno botao-campo" title="Baixar PDF">
                                        <i class="ph ph-download-simple fs-5" aria-hidden="true"></i><span class="visually-hidden">Baixar PDF</span></button>
                                </div>
                            </form>
                        </c:otherwise>
                    </c:choose>

                    <c:choose>
                        <c:when test="${not empty erro}">
                            <div class="alert alert-danger mb-0" role="alert"><c:out value="${erro}"/></div>
                        </c:when>

                        <c:when test="${tipo == 'estoque'}">
                            <c:choose>
                                <c:when test="${empty produtos}">
                                    <p class="mb-0">Nenhum produto ativo está sem estoque.</p>
                                </c:when>
                                <c:otherwise>
                                    <div class="caixa-tabela">
                                        <table class="table tabela">
                                            <caption class="visually-hidden">Produtos sem estoque, em ordem de descrição</caption>
                                            <thead>
                                            <tr>
                                                <th scope="col">ID</th>
                                                <th scope="col">Descrição</th>
                                                <th scope="col" class="text-end">Preço</th>
                                                <th scope="col"><span class="visually-hidden">Ações</span></th>
                                            </tr>
                                            </thead>
                                            <tbody>
                                            <c:forEach var="produto" items="${produtos}">
                                                <tr>
                                                    <td class="texto-apoio">${produto.id}</td>
                                                    <td><c:out value="${produto.descricao}"/></td>
                                                    <td class="text-end text-nowrap"><fmt:formatNumber value="${produto.preco}" type="currency"/></td>
                                                    <td class="text-end">
                                                        <a href="${raiz}/admin/produtos?editar=${produto.id}" class="btn btn-sm btn-contorno">Editar<span class="visually-hidden"> <c:out value="${produto.descricao}"/></span></a>
                                                    </td>
                                                </tr>
                                            </c:forEach>
                                            </tbody>
                                        </table>
                                    </div>
                                </c:otherwise>
                            </c:choose>
                        </c:when>

                        <c:when test="${empty linhas}">
                            <p class="mb-0">Nenhuma compra de ${periodo}.</p>
                        </c:when>

                        <c:when test="${tipo == 'clientes'}">
                            <div class="caixa-tabela">
                                <table class="table tabela">
                                    <caption class="visually-hidden">Compras por cliente, de ${periodo}</caption>
                                    <thead>
                                    <tr>
                                        <th scope="col">ID</th>
                                        <th scope="col">Cliente</th>
                                        <th scope="col" class="text-end">Compras</th>
                                        <th scope="col" class="text-end">Total comprado</th>
                                    </tr>
                                    </thead>
                                    <tbody>
                                    <c:forEach var="linha" items="${linhas}">
                                        <tr>
                                            <td class="texto-apoio">${linha.usuarioId}</td>
                                            <td><c:out value="${linha.nome}"/> <span class="texto-apoio">· <c:out value="${linha.login}"/></span></td>
                                            <td class="text-end">${linha.compras}</td>
                                            <td class="text-end text-nowrap"><fmt:formatNumber value="${linha.total}" type="currency"/></td>
                                        </tr>
                                    </c:forEach>
                                    </tbody>
                                </table>
                            </div>
                        </c:when>

                        <c:otherwise>
                            <div class="caixa-tabela">
                                <table class="table tabela">
                                    <caption class="visually-hidden">Valor recebido por dia, de ${periodo}</caption>
                                    <thead>
                                    <tr>
                                        <th scope="col">Data</th>
                                        <th scope="col" class="text-end">Pedidos</th>
                                        <th scope="col" class="text-end">Valor recebido</th>
                                    </tr>
                                    </thead>
                                    <tbody>
                                    <c:forEach var="linha" items="${linhas}">
                                        <tr>
                                            <td>${linha.data}</td>
                                            <td class="text-end">${linha.pedidos}</td>
                                            <td class="text-end text-nowrap"><fmt:formatNumber value="${linha.valor}" type="currency"/></td>
                                        </tr>
                                    </c:forEach>
                                    </tbody>
                                    <tfoot>
                                    <tr>
                                        <td>Total no período</td>
                                        <td></td>
                                        <td class="text-end text-nowrap"><fmt:formatNumber value="${totalPeriodo}" type="currency"/></td>
                                    </tr>
                                    </tfoot>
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
