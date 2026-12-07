package ufc.servlet;

import ufc.dao.VendaDAO;
import ufc.modelo.Usuario;
import ufc.modelo.Venda;
import ufc.util.Numeros;
import ufc.util.Sessao;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * Servlet dos pedidos do cliente.
 */
@WebServlet("/minha-conta/pedidos")
public class MeusPedidosServlet extends HttpServlet {

    private final VendaDAO vendaDAO = new VendaDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Usuario logado = Sessao.getUsuarioLogado(request);
        String id = request.getParameter("id");

        if (id == null) {
            request.setAttribute("pedidos", vendaDAO.listarDoUsuario(logado.getId()));
            request.getRequestDispatcher("/WEB-INF/views/pedidos.jsp").forward(request, response);
            return;
        }

        Venda pedido = vendaDAO.findById(Numeros.lerInteiro(id));
        if (pedido == null || pedido.getUsuario().getId() != logado.getId()) {
            Sessao.definirMensagem(request, "warning", "Pedido não encontrado.");
            response.sendRedirect(request.getContextPath() + "/minha-conta/pedidos");
            return;
        }

        request.setAttribute("pedido", pedido);
        String pagina = request.getParameter("novo") != null ? "pedido-confirmado.jsp" : "pedido.jsp";
        request.getRequestDispatcher("/WEB-INF/views/" + pagina).forward(request, response);
    }
}
