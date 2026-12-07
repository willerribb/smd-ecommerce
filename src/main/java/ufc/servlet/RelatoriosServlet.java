package ufc.servlet;

import ufc.dao.ProdutoDAO;
import ufc.dao.RelatorioDAO;
import ufc.modelo.ComprasCliente;
import ufc.modelo.Produto;
import ufc.modelo.RecebidoDia;
import ufc.util.Datas;
import ufc.util.RelatorioPdf;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.math.BigDecimal;
import java.text.NumberFormat;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Locale;

/**
 * Servlet dos relatórios do administrador.
 */
@WebServlet("/admin/relatorios")
public class RelatoriosServlet extends HttpServlet {

    private static final DateTimeFormatter DATA = DateTimeFormatter.ofPattern("dd/MM/yyyy");
    private static final DateTimeFormatter GERADO_EM = DateTimeFormatter.ofPattern("dd/MM/yyyy 'às' HH:mm");
    private static final Locale BRASIL = new Locale("pt", "BR");

    private final RelatorioDAO relatorioDAO = new RelatorioDAO();
    private final ProdutoDAO produtoDAO = new ProdutoDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String tipo = request.getParameter("tipo");
        if (!"estoque".equals(tipo) && !"dias".equals(tipo)) {
            tipo = "clientes";
        }
        request.setAttribute("tipo", tipo);

        boolean pdf = "pdf".equals(request.getParameter("formato"));
        LocalDate hoje = LocalDate.now();

        if ("estoque".equals(tipo)) {
            List<Produto> produtos = produtoDAO.listarSemEstoque();
            if (pdf) {
                baixarEstoque(response, produtos, hoje);
                return;
            }
            request.setAttribute("produtos", produtos);
            mostrarPagina(request, response);
            return;
        }

        LocalDate de = Datas.ler(request.getParameter("de"));
        LocalDate ate = Datas.ler(request.getParameter("ate"));
        if (de == null) {
            de = hoje.minusDays(29);
        }
        if (ate == null) {
            ate = hoje;
        }
        String periodo = de.format(DATA) + " a " + ate.format(DATA);
        request.setAttribute("de", de.toString());
        request.setAttribute("ate", ate.toString());
        request.setAttribute("periodo", periodo);

        if (de.isAfter(ate)) {
            request.setAttribute("erro", "A data inicial deve vir antes da final.");
        } else if ("clientes".equals(tipo)) {
            List<ComprasCliente> linhas = relatorioDAO.comprasPorCliente(de, ate);
            if (pdf) {
                baixarClientes(response, linhas, periodo, de, ate);
                return;
            }
            request.setAttribute("linhas", linhas);
        } else {
            List<RecebidoDia> linhas = relatorioDAO.recebidoPorDia(de, ate);
            BigDecimal total = BigDecimal.ZERO;
            for (RecebidoDia dia : linhas) {
                total = total.add(dia.getValor());
            }
            if (pdf) {
                baixarDias(response, linhas, total, periodo, de, ate);
                return;
            }
            request.setAttribute("linhas", linhas);
            request.setAttribute("totalPeriodo", total);
        }
        mostrarPagina(request, response);
    }

    private void baixarClientes(HttpServletResponse response, List<ComprasCliente> linhas, String periodo,
                                LocalDate de, LocalDate ate) throws IOException {
        NumberFormat reais = NumberFormat.getCurrencyInstance(BRASIL);
        RelatorioPdf pdf = new RelatorioPdf("Compras por cliente",
                new String[]{"Período: " + periodo, geradoEm()},
                new String[]{"ID", "Cliente", "Login", "Compras", "Total"},
                new float[]{0.08f, 0.37f, 0.25f, 0.12f, 0.18f},
                new boolean[]{false, false, false, true, true});
        for (ComprasCliente linha : linhas) {
            pdf.adicionarLinha(String.valueOf(linha.getUsuarioId()), linha.getNome(), linha.getLogin(),
                    String.valueOf(linha.getCompras()), reais.format(linha.getTotal()));
        }
        pdf.definirTextoVazio("Nenhuma compra de " + periodo + ".");
        enviar(response, pdf, "compras-por-cliente-" + de + "-a-" + ate);
    }

    private void baixarEstoque(HttpServletResponse response, List<Produto> produtos, LocalDate hoje)
            throws IOException {
        NumberFormat reais = NumberFormat.getCurrencyInstance(BRASIL);
        RelatorioPdf pdf = new RelatorioPdf("Produtos sem estoque", new String[]{geradoEm()},
                new String[]{"ID", "Descrição", "Preço"},
                new float[]{0.1f, 0.65f, 0.25f},
                new boolean[]{false, false, true});
        for (Produto produto : produtos) {
            pdf.adicionarLinha(String.valueOf(produto.getId()), produto.getDescricao(), reais.format(produto.getPreco()));
        }
        pdf.definirTextoVazio("Nenhum produto ativo está sem estoque.");
        enviar(response, pdf, "produtos-sem-estoque-" + hoje);
    }

    private void baixarDias(HttpServletResponse response, List<RecebidoDia> linhas, BigDecimal total,
                            String periodo, LocalDate de, LocalDate ate) throws IOException {
        NumberFormat reais = NumberFormat.getCurrencyInstance(BRASIL);
        RelatorioPdf pdf = new RelatorioPdf("Valor recebido por dia",
                new String[]{"Período: " + periodo, geradoEm()},
                new String[]{"Data", "Pedidos", "Valor recebido"},
                new float[]{0.4f, 0.25f, 0.35f},
                new boolean[]{false, true, true});
        for (RecebidoDia dia : linhas) {
            pdf.adicionarLinha(dia.getData(), String.valueOf(dia.getPedidos()), reais.format(dia.getValor()));
        }
        pdf.definirTotais("Total no período", "", reais.format(total));
        pdf.definirTextoVazio("Nenhuma compra de " + periodo + ".");
        enviar(response, pdf, "valor-recebido-por-dia-" + de + "-a-" + ate);
    }

    private String geradoEm() {
        return "Gerado em " + LocalDateTime.now().format(GERADO_EM);
    }

    private void enviar(HttpServletResponse response, RelatorioPdf pdf, String nome) throws IOException {
        response.setContentType("application/pdf");
        response.setHeader("Content-Disposition", "attachment; filename=\"relatorio-" + nome + ".pdf\"");
        pdf.escrever(response.getOutputStream());
    }

    private void mostrarPagina(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/WEB-INF/views/admin/relatorios.jsp").forward(request, response);
    }
}
