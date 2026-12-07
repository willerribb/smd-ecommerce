package ufc.servlet;

import ufc.dao.UsuarioDAO;
import ufc.modelo.Usuario;
import ufc.util.Sessao;
import ufc.util.ValidadorUsuario;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;


/**
 * Servlet da troca de senha.
 */
@WebServlet("/minha-conta/senha")
public class AlterarSenhaServlet extends HttpServlet {

    private final UsuarioDAO usuarioDAO = new UsuarioDAO();

    private static final String PAGINA = "/WEB-INF/views/senha.jsp";

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher(PAGINA).forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        Usuario logado = Sessao.getUsuarioLogado(request);
        String senhaAtual = request.getParameter("senhaAtual");
        String novaSenha = request.getParameter("novaSenha");
        String confirmacao = request.getParameter("confirmacaoSenha");

        String erro = null;
        if (ValidadorUsuario.vazio(senhaAtual)
                || usuarioDAO.authenticate(logado.getLogin(), senhaAtual) == null) {
            erro = "A senha atual está incorreta.";
        }
        if (erro == null) {
            erro = ValidadorUsuario.validarNovaSenha(novaSenha, confirmacao);
        }
        if (erro == null && !usuarioDAO.changePassword(logado.getId(), novaSenha)) {
            erro = "Não foi possível alterar a senha agora. Tente novamente em alguns minutos.";
        }

        if (erro != null) {
            request.setAttribute("erro", erro);
            request.getRequestDispatcher(PAGINA).forward(request, response);
            return;
        }

        Sessao.definirMensagem(request, "success", "Sua senha foi alterada.");
        response.sendRedirect(request.getContextPath() + "/minha-conta/senha");
    }
}
