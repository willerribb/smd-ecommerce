package ufc.servlet;

import ufc.dao.CategoriaDAO;
import ufc.dao.ProdutoDAO;
import ufc.modelo.Categoria;
import ufc.modelo.Produto;
import ufc.util.Numeros;
import ufc.util.ValidadorUsuario;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Servlet da loja.
 */
@WebServlet("/loja")
public class LojaServlet extends HttpServlet {

    private final ProdutoDAO produtoDAO = new ProdutoDAO();
    private final CategoriaDAO categoriaDAO = new CategoriaDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String busca = ValidadorUsuario.limpar(request.getParameter("busca"));
        if (!ValidadorUsuario.vazio(busca)) {
            request.setAttribute("busca", busca);
            request.setAttribute("produtos", produtoDAO.buscarDisponiveis(busca));
            request.getRequestDispatcher("/WEB-INF/views/lista-produtos.jsp").forward(request, response);
            return;
        }

        String idCategoria = request.getParameter("categoria");
        if (idCategoria != null) {
            mostrarCategoria(request, response, idCategoria);
            return;
        }

        // categorias -> produtos
        Map<Categoria, List<Produto>> vitrine = new LinkedHashMap<>();
        for (Produto produto : produtoDAO.listarDisponiveis()) {
            vitrine.computeIfAbsent(produto.getCategoria(), c -> new ArrayList<>()).add(produto);
        }
        request.setAttribute("vitrine", vitrine);
        request.getRequestDispatcher("/WEB-INF/views/loja.jsp").forward(request, response);
    }

    private void mostrarCategoria(HttpServletRequest request, HttpServletResponse response, String valor)
            throws ServletException, IOException {
        Categoria categoria = categoriaDAO.findById(Numeros.lerInteiro(valor));
        if (categoria == null) {
            response.sendRedirect(request.getContextPath() + "/loja");
            return;
        }

        List<Produto> produtos = new ArrayList<>();
        for (Produto produto : produtoDAO.listarDisponiveis()) {
            if (produto.getCategoria().getId() == categoria.getId()) {
                produtos.add(produto);
            }
        }
        request.setAttribute("categoria", categoria);
        request.setAttribute("produtos", produtos);
        request.getRequestDispatcher("/WEB-INF/views/lista-produtos.jsp").forward(request, response);
    }
}
