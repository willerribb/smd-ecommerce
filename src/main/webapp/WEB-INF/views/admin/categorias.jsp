<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="raiz" value="${pageContext.request.contextPath}"/>
<c:set var="titulo" value="Categorias"/>
<c:set var="menuConta" value="categorias"/>
<c:set var="idEditado" value="${empty categoriaEditada ? -1 : categoriaEditada.id}"/>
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
                <section class="painel" aria-labelledby="tituloCategorias">
                    <h2 id="tituloCategorias" class="painel-titulo mb-4">Categorias</h2>

                    <c:if test="${not empty erro and idEditado == 0}">
                        <div class="alert alert-danger" role="alert"><c:out value="${erro}"/></div>
                    </c:if>
                    <form action="${raiz}/admin/categorias" method="post" class="needs-validation row g-3 align-items-end mb-4 formulario-conta" novalidate>
                        <input type="hidden" name="acao" value="salvar">
                        <input type="hidden" name="id" value="0">
                        <div class="col-sm">
                            <label for="nomeCategoria" class="form-label">Nova categoria</label>
                            <input type="text" class="form-control" id="nomeCategoria" name="nome" maxlength="100"
                                   value="<c:out value='${idEditado == 0 ? categoriaEditada.nome : ""}'/>" required>
                            <div class="invalid-feedback">Informe o nome da categoria.</div>
                        </div>
                        <div class="col-sm-auto d-grid">
                            <button type="submit" class="btn btn-escuro px-4 botao-campo">Criar categoria</button>
                        </div>
                    </form>

                    <c:choose>
                        <c:when test="${empty categorias}">
                            <p class="mb-0">Nenhuma categoria cadastrada ainda.</p>
                        </c:when>
                        <c:otherwise>
                            <div class="caixa-tabela">
                                <table class="table tabela">
                                    <thead>
                                    <tr>
                                        <th scope="col">Nome</th>
                                        <th scope="col" class="text-end">Produtos</th>
                                        <th scope="col"><span class="visually-hidden">Ações</span></th>
                                    </tr>
                                    </thead>
                                    <tbody>
                                    <c:forEach var="categoria" items="${categorias}">
                                        <tr>
                                            <c:choose>
                                                <c:when test="${categoria.id == idEditado}">
                                                    <td>
                                                        <form action="${raiz}/admin/categorias" method="post" id="formEditar"
                                                              class="needs-validation m-0" novalidate>
                                                            <input type="hidden" name="acao" value="salvar">
                                                            <input type="hidden" name="id" value="${categoria.id}">
                                                            <label for="editarNome" class="visually-hidden">Nome da categoria</label>
                                                            <input type="text" class="form-control campo-tabela ${not empty erro ? 'is-invalid' : ''}"
                                                                   id="editarNome" name="nome" maxlength="100" required autofocus
                                                                   value="<c:out value='${categoriaEditada.nome}'/>">
                                                            <div class="invalid-feedback">
                                                                <c:out value="${not empty erro ? erro : 'Informe o nome da categoria.'}"/>
                                                            </div>
                                                        </form>
                                                    </td>
                                                    <td class="text-end">${categoria.quantidadeProdutos}</td>
                                                    <td class="text-end">
                                                        <div class="d-inline-flex gap-2">
                                                            <button type="submit" form="formEditar" class="btn btn-sm btn-escuro">Salvar</button>
                                                            <a href="${raiz}/admin/categorias" class="btn btn-sm btn-contorno">Cancelar</a>
                                                        </div>
                                                    </td>
                                                </c:when>
                                                <c:otherwise>
                                                    <td><c:out value="${categoria.nome}"/></td>
                                                    <td class="text-end">${categoria.quantidadeProdutos}</td>
                                                    <td class="text-end">
                                                        <div class="d-inline-flex gap-2">
                                                            <a href="${raiz}/admin/categorias?editar=${categoria.id}" class="btn btn-sm btn-contorno">
                                                                Editar<span class="visually-hidden"> <c:out value="${categoria.nome}"/></span></a>
                                                            <form action="${raiz}/admin/categorias" method="post" class="m-0"
                                                                  data-confirmar="Excluir a categoria <c:out value='${categoria.nome}'/>?">
                                                                <input type="hidden" name="acao" value="excluir">
                                                                <input type="hidden" name="id" value="${categoria.id}">
                                                                <button type="submit" class="btn btn-sm btn-contorno text-danger">
                                                                    Excluir<span class="visually-hidden"> <c:out value="${categoria.nome}"/></span></button>
                                                            </form>
                                                        </div>
                                                    </td>
                                                </c:otherwise>
                                            </c:choose>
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
