package ufc.util;

import javax.servlet.http.Part;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.UUID;
import java.util.regex.Pattern;

/**
 * Gravação e exclusão das fotos dos produtos.
 */
public final class Fotos {

    public static final String PREFIXO = "fotos/";

    public static final long TAMANHO_MAXIMO = 2 * 1024 * 1024; // 2 MB

    public static final Pattern NOME_VALIDO = Pattern.compile(
            "[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\\.(jpg|png|webp)");

    private Fotos() {
    }

    public static Path pasta() {
        String configurada = System.getenv("IUVE_FOTOS");
        if (configurada != null && !configurada.trim().isEmpty()) {
            return Paths.get(configurada.trim());
        }
        return Paths.get(System.getProperty("user.home"), "iuve-fotos");
    }

    public static boolean enviada(Part parte) {
        return parte != null && parte.getSize() > 0;
    }

    // descobre o tipo do arquivo independente da extensão pelos bytes do header (o magic number)
    // se eu enviasse um arquivo aleatório com a extensão falsa, dava merda
    public static String extensao(Part parte) throws IOException {
        byte[] b = new byte[12];
        int lidos;
        try (InputStream entrada = parte.getInputStream()) {
            lidos = entrada.readNBytes(b, 0, b.length);
        }
        if (lidos >= 3 && (b[0] & 0xFF) == 0xFF && (b[1] & 0xFF) == 0xD8 && (b[2] & 0xFF) == 0xFF) {
            return "jpg";
        }
        if (lidos >= 8 && (b[0] & 0xFF) == 0x89 && b[1] == 'P' && b[2] == 'N' && b[3] == 'G'
                && b[4] == 0x0D && b[5] == 0x0A && b[6] == 0x1A && b[7] == 0x0A) {
            return "png";
        }
        if (lidos >= 12 && b[0] == 'R' && b[1] == 'I' && b[2] == 'F' && b[3] == 'F'
                && b[8] == 'W' && b[9] == 'E' && b[10] == 'B' && b[11] == 'P') {
            return "webp";
        }
        return null;
    }

    public static String salvar(Part parte, String extensao) throws IOException {
        Path pasta = pasta();
        Files.createDirectories(pasta);
        String nome = UUID.randomUUID() + "." + extensao;
        try (InputStream entrada = parte.getInputStream()) {
            Files.copy(entrada, pasta.resolve(nome));
        }
        return PREFIXO + nome;
    }

    public static void excluir(String caminho) {
        if (caminho == null || !caminho.startsWith(PREFIXO)) {
            return;
        }
        String nome = caminho.substring(PREFIXO.length());
        if (!NOME_VALIDO.matcher(nome).matches()) {
            return;
        }
        try {
            Files.deleteIfExists(pasta().resolve(nome));
        } catch (IOException e) {
            System.err.println("Não foi possível apagar a foto " + caminho + ": " + e.getMessage());
        }
    }
}
