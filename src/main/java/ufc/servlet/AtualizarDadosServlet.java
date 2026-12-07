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
 * Servlet da edição do perfil.
 */
@WebServlet("/minha-conta/dados")
public class AtualizarDadosServlet extends HttpServlet {

    static final String AVISO_ULTIMO_ADMIN = "Sua conta é a única de administrador e não pode ser excluída.";

    private final UsuarioDAO usuarioDAO = new UsuarioDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        mostrarPagina(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        Usuario logado = Sessao.getUsuarioLogado(request);

        String nome = ValidadorUsuario.limpar(request.getParameter("nome"));
        String login = ValidadorUsuario.limpar(request.getParameter("login"));
        String email = ValidadorUsuario.normalizarEmail(request.getParameter("email"));

        String erro = ValidadorUsuario.validarDados(nome, login, email, logado.getEndereco());
        if (erro == null && usuarioDAO.existeLogin(login, logado.getId())) {
            erro = "Esse nome de usuário já está em uso. Escolha outro.";
            request.setAttribute("campoErro", "login");
        }
        if (erro == null && usuarioDAO.existeEmail(email, logado.getId())) {
            erro = "Esse e-mail já está em uso por outra conta.";
            request.setAttribute("campoErro", "email");
        }

        Usuario atualizado = new Usuario(logado.getId(), nome, login, null,
                email, logado.getEndereco(), logado.isAdmin(), true);

        if (erro == null && !usuarioDAO.update(atualizado)) {
            erro = "Não foi possível salvar agora. Tente novamente em alguns minutos.";
        }
        if (erro != null) {
            mostrarErro(request, response, "dados", erro);
            return;
        }

        Sessao.atualizarUsuario(request, atualizado);
        Sessao.definirMensagem(request, "success", "Seus dados foram atualizados.");
        response.sendRedirect(request.getContextPath() + "/minha-conta/dados");
    }

    static void mostrarErro(HttpServletRequest request, HttpServletResponse response,
                            String secao, String erro) throws ServletException, IOException {
        request.setAttribute("secao", secao);
        request.setAttribute("erro", erro);
        mostrarPagina(request, response);
    }

    private static void mostrarPagina(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        Usuario logado = Sessao.getUsuarioLogado(request);
        if (logado.isAdmin() && new UsuarioDAO().contarAdminsAtivos() <= 1) {
            request.setAttribute("avisoUltimoAdmin", AVISO_ULTIMO_ADMIN);
        }
        request.getRequestDispatcher("/WEB-INF/views/editar-perfil.jsp").forward(request, response);
    }
}
