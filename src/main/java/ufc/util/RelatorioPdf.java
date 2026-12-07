package ufc.util;

import org.apache.pdfbox.pdmodel.PDDocument;
import org.apache.pdfbox.pdmodel.PDPage;
import org.apache.pdfbox.pdmodel.PDPageContentStream;
import org.apache.pdfbox.pdmodel.common.PDRectangle;
import org.apache.pdfbox.pdmodel.font.PDFont;
import org.apache.pdfbox.pdmodel.font.PDType1Font;
import org.apache.pdfbox.pdmodel.font.Standard14Fonts;

import java.io.IOException;
import java.io.OutputStream;
import java.util.ArrayList;
import java.util.List;

/**
 * Relatório em PDF com título, informações e uma tabela.
 */
public class RelatorioPdf {

    private static final float MARGEM = 50;
    private static final float TAMANHO = 10;
    private static final float ALTURA_LINHA = 18;
    private static final float ESPACO_COLUNAS = 10;

    private final String titulo;
    private final String[] informacoes;
    private final String[] colunas;
    private final float[] larguras;
    private final boolean[] aDireita;
    private final List<String[]> linhas = new ArrayList<>();
    private String[] totais;
    private String textoVazio = "";

    private final PDFont normal = new PDType1Font(Standard14Fonts.FontName.HELVETICA);
    private final PDFont negrito = new PDType1Font(Standard14Fonts.FontName.HELVETICA_BOLD);

    private PDDocument documento;
    private PDPageContentStream conteudo;
    private float y;
    private float larguraUtil;

    public RelatorioPdf(String titulo, String[] informacoes, String[] colunas, float[] larguras, boolean[] aDireita) {
        this.titulo = titulo;
        this.informacoes = informacoes;
        this.colunas = colunas;
        this.larguras = larguras;
        this.aDireita = aDireita;
    }

    public void adicionarLinha(String... valores) {
        linhas.add(valores);
    }

    public void definirTotais(String... valores) {
        totais = valores;
    }

    public void definirTextoVazio(String texto) {
        textoVazio = texto;
    }

    public void escrever(OutputStream saida) throws IOException {
        try (PDDocument documento = new PDDocument()) {
            this.documento = documento;
            novaPagina();

            escreverTexto("IUVe", negrito, 12, MARGEM, y);
            y -= 24;
            escreverTexto(titulo, negrito, 18, MARGEM, y);
            y -= 20;
            for (String informacao : informacoes) {
                escreverTexto(informacao, normal, TAMANHO, MARGEM, y);
                y -= 14;
            }
            y -= 22;

            if (linhas.isEmpty()) {
                escreverTexto(textoVazio, normal, TAMANHO, MARGEM, y);
            } else {
                escreverCabecalho();
                for (String[] linha : linhas) {
                    if (y < MARGEM) {
                        novaPagina();
                        escreverCabecalho();
                    }
                    escreverLinha(linha, normal);
                }
                if (totais != null) {
                    y += 8;
                    tracarLinha();
                    y -= 17;
                    escreverLinha(totais, negrito);
                }
            }
            conteudo.close();
            documento.save(saida);
        }
    }

    private void novaPagina() throws IOException {
        if (conteudo != null) {
            conteudo.close();
        }
        PDPage pagina = new PDPage(PDRectangle.A4);
        documento.addPage(pagina);
        conteudo = new PDPageContentStream(documento, pagina);
        larguraUtil = pagina.getMediaBox().getWidth() - 2 * MARGEM;
        y = pagina.getMediaBox().getHeight() - MARGEM;
    }

    private void escreverCabecalho() throws IOException {
        escreverLinha(colunas, negrito);
        y += ALTURA_LINHA - 6;
        tracarLinha();
        y -= 14;
    }

    private void escreverLinha(String[] valores, PDFont fonte) throws IOException {
        float x = MARGEM;
        for (int i = 0; i < valores.length; i++) {
            float largura = larguras[i] * larguraUtil;
            float espaco = i == valores.length - 1 ? 0 : ESPACO_COLUNAS;
            float posicao = aDireita[i]
                    ? x + largura - espaco - fonte.getStringWidth(valores[i]) / 1000 * TAMANHO
                    : x;
            escreverTexto(valores[i], fonte, TAMANHO, posicao, y);
            x += largura;
        }
        y -= ALTURA_LINHA;
    }

    private void tracarLinha() throws IOException {
        conteudo.setLineWidth(0.5f);
        conteudo.moveTo(MARGEM, y);
        conteudo.lineTo(MARGEM + larguraUtil, y);
        conteudo.stroke();
    }

    private void escreverTexto(String texto, PDFont fonte, float tamanho, float x, float y) throws IOException {
        conteudo.beginText();
        conteudo.setFont(fonte, tamanho);
        conteudo.newLineAtOffset(x, y);
        conteudo.showText(texto);
        conteudo.endText();
    }
}
