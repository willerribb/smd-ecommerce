<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="raiz" value="${pageContext.request.contextPath}"/>
<c:set var="titulo" value="Produtos"/>
<c:set var="menuConta" value="produtos"/>
<c:set var="atual" value='aria-current="page"'/>
<c:set var="editando" value="${not empty produtoEditado}"/>
<c:set var="comErro" value="${not empty erro}"/>
<c:set var="valorDescricao" value="${comErro ? param.descricao : produtoEditado.descricao}"/>
<c:if test="${editando}">
    <fmt:formatNumber var="precoDoBanco" value="${produtoEditado.preco}"
                      minFractionDigits="2" maxFractionDigits="2" groupingUsed="false"/>
</c:if>
<c:set var="valorPreco" value="${comErro ? param.preco : precoDoBanco}"/>
<c:set var="valorQuantidade" value="${comErro ? param.quantidade : produtoEditado.quantidade}"/>
<c:set var="valorCategoria" value="${comErro ? param.categoria : produtoEditado.categoria.id}"/>
<c:set var="temFoto" value="${editando and not empty produtoEditado.foto}"/>
<c:set var="verInativos" value="${param.situacao == 'inativos'}"/>
<c:set var="lista" value="${verInativos ? produtosInativos : produtosAtivos}"/>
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

                <section class="painel mb-4" aria-labelledby="tituloForm">
                    <h2 id="tituloForm" class="painel-titulo">${editando ? 'Editar produto' : 'Novo produto'}</h2>
                    <c:if test="${editando}">
                        <p class="painel-subtitulo"><c:out value="${produtoEditado.descricao}"/></p>
                    </c:if>

                    <c:if test="${comErro}">
                        <div class="alert alert-danger" role="alert"><c:out value="${erro}"/></div>
                    </c:if>

                    <c:choose>
                        <c:when test="${empty categorias}">
                            <p class="mb-0">
                                Todo produto pertence a uma categoria.
                                <a href="${raiz}/admin/categorias">Crie a primeira categoria</a> para cadastrar produtos.
                            </p>
                        </c:when>

                        <c:otherwise>
                            <form action="${raiz}/admin/produtos" method="post" enctype="multipart/form-data"
                                  class="needs-validation d-flex flex-wrap gap-4 ${editando ? '' : 'mt-4'}" novalidate>
                                <input type="hidden" name="acao" value="salvar">
                                <input type="hidden" name="id" value="${editando ? produtoEditado.id : 0}">

                                <div class="foto-produto">
                                    <span class="form-label d-block">Foto</span>
                                    <div class="foto-previa mb-2">
                                        <c:choose>
                                            <c:when test="${temFoto}">
                                                <img src="${raiz}/<c:out value='${produtoEditado.foto}'/>" alt="Foto atual" class="miniatura miniatura-foto">
                                            </c:when>
                                            <c:otherwise>
                                                <img src="" alt="" class="miniatura miniatura-foto" hidden>
                                                <span class="miniatura miniatura-foto miniatura-vazia" aria-hidden="true"><i class="ph ph-image"></i></span>
                                            </c:otherwise>
                                        </c:choose>
                                    </div>
                                    <div class="d-flex gap-2">
                                        <%-- 2097152 bytes = 2 MB --%>
                                        <input type="file" class="visually-hidden" id="fotoProduto" name="foto"
                                               accept="image/jpeg,image/png,image/webp" data-tamanho-maximo="2097152"
                                               data-previa aria-describedby="ajudaFoto">
                                        <label for="fotoProduto" class="btn btn-sm btn-contorno">${temFoto ? 'Trocar foto' : 'Escolher foto'}</label>
                                        <c:if test="${temFoto}">
                                            <input type="checkbox" class="btn-check" id="removerFoto" name="removerFoto" value="sim"
                                                   autocomplete="off" ${comErro and not empty param.removerFoto ? 'checked' : ''}>
                                            <label for="removerFoto" class="btn btn-sm btn-contorno text-danger">Remover</label>
                                        </c:if>
                                    </div>
                                    <div id="ajudaFoto" class="form-text">
                                        JPG, PNG ou WebP, até 2 MB.
                                    </div>
                                    <div class="invalid-feedback">A foto deve ter até 2 MB.</div>
                                </div>

                                <div class="flex-grow-1 campos-produto">
                                    <div class="mb-3">
                                        <label for="descricaoProduto" class="form-label">Descrição</label>
                                        <input type="text" class="form-control" id="descricaoProduto" name="descricao"
                                               value="<c:out value='${valorDescricao}'/>" maxlength="255" required>
                                        <div class="invalid-feedback">Informe a descrição do produto.</div>
                                    </div>
                                    <div class="row g-3 mb-4">
                                        <div class="col-md-6">
                                            <label for="categoriaProduto" class="form-label">Categoria</label>
                                            <select class="form-select" id="categoriaProduto" name="categoria" required>
                                                <option value="">Escolha...</option>
                                                <c:forEach var="categoria" items="${categorias}">
                                                    <option value="${categoria.id}" ${categoria.id == valorCategoria ? 'selected' : ''}>
                                                        <c:out value="${categoria.nome}"/>
                                                    </option>
                                                </c:forEach>
                                            </select>
                                            <div class="invalid-feedback">Escolha uma categoria.</div>
                                        </div>
                                        <div class="col-sm-6 col-md-3">
                                            <label for="precoProduto" class="form-label">Preço (R$)</label>
                                            <input type="text" class="form-control" id="precoProduto" name="preco"
                                                   value="<c:out value='${valorPreco}'/>" placeholder="0,00"
                                                   inputmode="decimal" maxlength="14" autocomplete="off"
                                                   pattern="\d{1,3}(\.\d{3})*(,\d{1,2})?|\d+([.,]\d{1,2})?" required>
                                            <div class="invalid-feedback">Informe um preço como 59,90.</div>
                                        </div>
                                        <div class="col-sm-6 col-md-3">
                                            <label for="quantidadeProduto" class="form-label">Estoque</label>
                                            <input type="number" class="form-control" id="quantidadeProduto" name="quantidade"
                                                   value="<c:out value='${valorQuantidade}'/>"
                                                   min="0" step="1" inputmode="numeric" required>
                                            <div class="invalid-feedback">Informe zero ou mais.</div>
                                        </div>
                                    </div>
                                    <div class="d-flex flex-wrap gap-2">
                                        <button type="submit" class="btn btn-escuro btn-lg px-4">
                                            ${editando ? 'Salvar alterações' : 'Criar produto'}
                                        </button>
                                        <c:if test="${editando}">
                                            <a href="${raiz}/admin/produtos" class="btn btn-contorno btn-lg px-4">Cancelar</a>
                                        </c:if>
                                    </div>
                                </div>
                            </form>
                        </c:otherwise>
                    </c:choose>
                </section>

                <section class="painel" aria-labelledby="tituloLista">
                    <div class="d-flex flex-wrap justify-content-between align-items-center gap-3 mb-3">
                        <h2 id="tituloLista" class="h3 mb-0">Todos os produtos</h2>
                        <c:if test="${editando}">
                            <a href="${raiz}/admin/produtos" class="btn btn-primary rounded-pill px-3"><i class="ph ph-plus" aria-hidden="true"></i>Novo produto</a>
                        </c:if>
                    </div>
                    <nav class="segmentado nav mb-3" aria-label="Situação dos produtos">
                        <a class="nav-link" href="${raiz}/admin/produtos" ${verInativos ? '' : atual}>Ativos (${fn:length(produtosAtivos)})</a>
                        <a class="nav-link" href="${raiz}/admin/produtos?situacao=inativos" ${verInativos ? atual : ''}>Inativos (${fn:length(produtosInativos)})</a>
                    </nav>

                    <c:choose>
                        <c:when test="${empty lista}">
                            <p class="mb-0">
                                ${verInativos ? 'Nenhum produto inativo.' : (empty produtosInativos ? 'Nenhum produto cadastrado ainda.' : 'Nenhum produto ativo no momento.')}
                            </p>
                        </c:when>
                        <c:otherwise>
                            <div class="caixa-tabela">
                                <table class="table tabela">
                                    <thead>
                                    <tr>
                                        <th scope="col">Produto</th>
                                        <th scope="col">Categoria</th>
                                        <th scope="col" class="text-end">Preço</th>
                                        <th scope="col" class="text-end">Estoque</th>
                                        <th scope="col"><span class="visually-hidden">Ações</span></th>
                                    </tr>
                                    </thead>
                                    <tbody>
                                    <c:forEach var="produto" items="${lista}">
                                        <tr>
                                            <td>
                                                <span class="d-flex align-items-center gap-3">
                                                    <c:set var="produtoMiniatura" value="${produto}"/>
                                                    <c:set var="classeMiniatura" value=""/>
                                                    <%@ include file="/WEB-INF/views/fragmentos/miniatura.jspf" %>
                                                    <c:out value="${produto.descricao}"/>
                                                </span>
                                            </td>
                                            <td><c:out value="${produto.categoria.nome}"/></td>
                                            <td class="text-end text-nowrap"><fmt:formatNumber value="${produto.preco}" type="currency"/></td>
                                            <td class="text-end">${produto.quantidade}</td>
                                            <td class="text-end">
                                                <div class="d-inline-flex gap-2">
                                                    <a href="${raiz}/admin/produtos?editar=${produto.id}" class="btn btn-sm btn-contorno">
                                                        Editar<span class="visually-hidden"> <c:out value="${produto.descricao}"/></span></a>
                                                    <c:choose>
                                                        <c:when test="${verInativos}">
                                                            <form action="${raiz}/admin/produtos" method="post" class="m-0">
                                                                <input type="hidden" name="acao" value="reativar">
                                                                <input type="hidden" name="id" value="${produto.id}">
                                                                <button type="submit" class="btn btn-sm btn-contorno">
                                                                    Reativar<span class="visually-hidden"> <c:out value="${produto.descricao}"/></span></button>
                                                            </form>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <form action="${raiz}/admin/produtos" method="post" class="m-0"
                                                                  data-confirmar="Excluir o produto <c:out value='${produto.descricao}'/>?">
                                                                <input type="hidden" name="acao" value="excluir">
                                                                <input type="hidden" name="id" value="${produto.id}">
                                                                <button type="submit" class="btn btn-sm btn-contorno text-danger">
                                                                    Excluir<span class="visually-hidden"> <c:out value="${produto.descricao}"/></span></button>
                                                            </form>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </div>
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
