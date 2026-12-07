function focarPrimeiroCampo(elemento) {
    const campos = [...elemento.querySelectorAll("input:not([type=hidden])")];
    const campo = campos.find(c => !c.value) || campos[0];
    if (campo) campo.focus();
}
function recarregarAoVoltar() {
    window.addEventListener("pageshow", evento => {
        if (evento.persisted) {
            window.location.reload();
        }
    });
}
function validarFormularios() {
    document.querySelectorAll("form.needs-validation").forEach(form => {
        form.addEventListener("submit", evento => {
            form.querySelectorAll("[data-confirma]").forEach(campo => conferirConfirmacao(campo, true));
            if (form.checkValidity()) {
                form.classList.remove("was-validated");
            } else {
                evento.preventDefault();
                evento.stopPropagation();
                form.classList.add("was-validated");
            }
        });
    });
}
function conferirConfirmacao(campo, final) {
    const original = document.getElementById(campo.dataset.confirma);
    const iguais = campo.value === original.value;
    const digitando = !final && original.value.startsWith(campo.value);
    campo.setCustomValidity(iguais ? "" : "As senhas não são iguais.");
    campo.classList.toggle("is-invalid", campo.value !== "" && !iguais && !digitando);
}
function conferirSenhas() {
    document.querySelectorAll("[data-confirma]").forEach(campo => {
        const original = document.getElementById(campo.dataset.confirma);
        campo.addEventListener("input", () => conferirConfirmacao(campo, false));
        campo.addEventListener("change", () => conferirConfirmacao(campo, true));
        original.addEventListener("input", () => {
            if (campo.value !== "") conferirConfirmacao(campo, true);
        });
    });
}
function focarAoAbrir() {
    document.querySelectorAll(".modal").forEach(modal => {
        modal.addEventListener("shown.bs.modal", () => focarPrimeiroCampo(modal));
    });
}
function alternarPaineis() {
    document.querySelectorAll("[data-alternar]").forEach(botao => {
        botao.addEventListener("click", () => {
            const destino = document.getElementById(botao.dataset.alternar);
            destino.parentElement.querySelectorAll(":scope > [data-painel]").forEach(painel => {
                painel.hidden = painel !== destino;
            });
            focarPrimeiroCampo(destino);
        });
    });
}
function mostrarSenha() {
    document.querySelectorAll("[data-mostrar-senha]").forEach(botao => {
        const campo = document.getElementById(botao.dataset.mostrarSenha);
        botao.addEventListener("click", () => {
            const mostrar = campo.type === "password";
            campo.type = mostrar ? "text" : "password";
            botao.setAttribute("aria-pressed", String(mostrar));
        });
    });
}
function confirmarEnvio() {
    document.querySelectorAll("form[data-confirmar]").forEach(form => {
        form.addEventListener("submit", evento => {
            if (!window.confirm(form.dataset.confirmar)) {
                evento.preventDefault();
            }
        });
    });
}
function limitarArquivos() {
    document.querySelectorAll("input[type=file][data-tamanho-maximo]").forEach(campo => {
        campo.addEventListener("change", () => {
            const arquivo = campo.files[0];
            const grandeDemais = arquivo !== undefined && arquivo.size > Number(campo.dataset.tamanhoMaximo);
            campo.setCustomValidity(grandeDemais ? "Arquivo grande demais." : "");
            campo.classList.toggle("is-invalid", grandeDemais);
        });
    });
}
function limparErroServidor() {
    document.querySelectorAll("[data-erro-servidor]").forEach(campo => {
        campo.addEventListener("input", () => {
            campo.classList.remove("is-invalid");
            campo.removeAttribute("aria-invalid");
            const mensagem = campo.parentElement.querySelector(".invalid-feedback[data-mensagem-padrao]");
            if (mensagem) mensagem.textContent = mensagem.dataset.mensagemPadrao;
        }, {once: true});
    });
}
function etapasCadastro() {
    document.querySelectorAll("form[data-etapas]").forEach(form => {
        const etapas = [...form.querySelectorAll("fieldset[data-etapa]")];
        const mostrar = indice => {
            etapas.forEach((etapa, i) => { etapa.hidden = i !== indice; });
            focarPrimeiroCampo(etapas[indice]);
        };
        const avancar = etapa => {
            const campos = [...etapa.querySelectorAll("input, select")];
            campos.filter(campo => campo.dataset.confirma).forEach(campo => conferirConfirmacao(campo, true));
            if (campos.every(campo => campo.checkValidity())) {
                etapa.classList.remove("was-validated");
                mostrar(etapas.indexOf(etapa) + 1);
            } else {
                etapa.classList.add("was-validated");
            }
        };
        form.addEventListener("submit", () => {
            const comErro = etapas.find(etapa => etapa.querySelector(":invalid"));
            if (comErro && comErro.hidden) {
                mostrar(etapas.indexOf(comErro));
                comErro.classList.add("was-validated");
            }
        });
        etapas.forEach((etapa, i) => {
            etapa.querySelectorAll("[data-avancar]").forEach(botao => botao.addEventListener("click", () => avancar(etapa)));
            etapa.querySelectorAll("[data-voltar]").forEach(botao => botao.addEventListener("click", () => mostrar(i - 1)));
            if (i < etapas.length - 1) {
                etapa.addEventListener("keydown", evento => {
                    if (evento.key === "Enter" && evento.target.tagName === "INPUT") {
                        evento.preventDefault();
                        avancar(etapa);
                    }
                });
            }
        });
    });
}
function mostrarPrevia() {
    document.querySelectorAll("input[type=file][data-previa]").forEach(campo => {
        const bloco = campo.closest(".foto-produto");
        const imagem = bloco.querySelector(".foto-previa img");
        const vazia = bloco.querySelector(".foto-previa .miniatura-vazia");
        const remover = bloco.querySelector("#removerFoto");
        campo.addEventListener("change", () => {
            const arquivo = campo.files[0];
            if (!arquivo || !campo.checkValidity()) return;
            imagem.src = URL.createObjectURL(arquivo);
            imagem.hidden = false;
            if (vazia) vazia.hidden = true;
            if (remover) remover.checked = false;
        });
    });
}
function painelBusca() {
    const campo = document.getElementById("busca");
    const painel = document.getElementById("sugestoesBusca");
    if (!campo || !painel) return;
    campo.addEventListener("focus", () => { painel.hidden = false; });
    campo.addEventListener("blur", () => { painel.hidden = true; });
    campo.addEventListener("keydown", evento => {
        if (evento.key === "Escape") painel.hidden = true;
    });
}

// atualizar o carrinho não recarrega mais a página (obrigado stackoverflow)
function carrinhoasync() {
    let fila = Promise.resolve();

    document.addEventListener("submit", evento => {
        const form = evento.target;
        if (!form.matches("form[data-carrinho]")) return;
        evento.preventDefault();
        const dados = new URLSearchParams(new FormData(form));
        const botao = evento.submitter;
        if (botao && botao.name) dados.append(botao.name, botao.value);
        fila = fila.then(() => enviarCarrinho(form.action, dados));
    });

    async function enviarCarrinho(endereco, dados) {
        let pagina;
        try {
            const resposta = await fetch(endereco, {method: "POST", body: dados});
            if (!resposta.ok) throw new Error(resposta.status);
            pagina = new DOMParser().parseFromString(await resposta.text(), "text/html");
        } catch (e) {
            enviarSemFetch(endereco, dados);
            return;
        }
        const foco = lembrarFoco();
        document.querySelectorAll("[data-vivo]").forEach(parte => {
            const nova = pagina.querySelector(`[data-vivo="${parte.dataset.vivo}"]`);
            if (nova) parte.innerHTML = nova.innerHTML;
        });
        mostrarAviso(pagina.querySelector("[data-mensagens] .alert"));
        devolverFoco(foco);
    }

    function mostrarAviso(aviso) {
        document.querySelectorAll("[data-aviso-vivo]").forEach(antigo => antigo.remove());
        if (!aviso) return;
        aviso.setAttribute("data-aviso-vivo", "");
        const lateral = document.querySelector(".carrinho-lateral.show [data-avisos-carrinho]");
        const destino = lateral || document.querySelector("[data-mensagens]");
        if (!destino) return;
        destino.prepend(aviso);
        if (!lateral) aviso.scrollIntoView({block: "nearest"});
    }

    function lembrarFoco() {
        const ativo = document.activeElement;
        const parte = ativo && ativo.closest("[data-vivo]");
        if (!parte) return null;
        return {
            parte: parte.dataset.vivo,
            produto: ativo.form && ativo.form.elements.id ? ativo.form.elements.id.value : null,
            valor: ativo.value
        };
    }

    function devolverFoco(foco) {
        if (!foco) return;
        const parte = document.querySelector(`[data-vivo="${foco.parte}"]`);
        if (!parte) return;
        const form = [...parte.querySelectorAll("form[data-carrinho]")]
            .find(f => f.elements.id && f.elements.id.value === foco.produto);
        const alvo = form
            ? form.querySelector(`button[value="${foco.valor}"]`) || form.querySelector("button")
            : parte.querySelector("button, a[href]");
        if (alvo) alvo.focus();
    }

    function enviarSemFetch(endereco, dados) {
        const form = document.createElement("form");
        form.method = "post";
        form.action = endereco;
        dados.forEach((valor, nome) => {
            const campo = document.createElement("input");
            campo.type = "hidden";
            campo.name = nome;
            campo.value = valor;
            form.append(campo);
        });
        document.body.append(form);
        form.submit();
    }
}

recarregarAoVoltar();
validarFormularios();
conferirSenhas();
focarAoAbrir();
alternarPaineis();
mostrarSenha();
confirmarEnvio();
limitarArquivos();
limparErroServidor();
etapasCadastro();
mostrarPrevia();
painelBusca();
carrinhoasync();