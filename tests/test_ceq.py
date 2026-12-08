"""Testes de validação do código de simulação (verificam resultados conhecidos)."""
import numpy as np
import pytest

from ceq.abordagens import ajustar_modelo, matriz_planejamento, padronizar
from ceq.cartas import (
    calibrar_limiar,
    comprimento_sequencia,
    estatistica_cusum,
    estatistica_shewhart,
    maximo_acumulado,
)
from ceq.falhas import injetar_falha
from ceq.simulacao import ParametrosMetrica, calendario, ruido_ar1, simular


@pytest.fixture
def rng():
    return np.random.default_rng(123)


def test_ruido_ar1_tem_variancia_e_autocorrelacao_corretas(rng):
    x = ruido_ar1(0.6, 0.08, 400, 500, rng)
    assert x.std() == pytest.approx(0.08, rel=0.03)
    r1 = np.mean(x[:, 1:] * x[:, :-1]) / np.mean(x**2)
    assert r1 == pytest.approx(0.6, abs=0.02)


def test_calendario_fim_de_mes_e_dia_da_semana():
    cal = calendario(60, "2024-01-01")  # 2024-01-01 é segunda-feira
    assert cal["dia_semana"].iloc[0] == 0
    assert cal.loc[cal["fim_de_mes"] == 1, "data"].dt.day.tolist() == [31, 29]


def test_shewhart_arl0_proximo_de_370(rng):
    z = rng.standard_normal((4000, 3000))
    rl, cens = comprimento_sequencia(maximo_acumulado(estatistica_shewhart(z)), 3.0)
    assert cens.mean() < 0.001
    assert rl.mean() == pytest.approx(370.4, rel=0.06)


def test_cusum_k05_h477_arl0_proximo_de_370_unilateral_combinado(rng):
    # CUSUM bilateral com k=0,5 e h=4,77: ARL₀ ≈ 370 (Montgomery, tabela de CUSUM)
    z = rng.standard_normal((3000, 3000))
    rl, _ = comprimento_sequencia(maximo_acumulado(estatistica_cusum(z, 0.5)), 4.77)
    assert rl.mean() == pytest.approx(370, rel=0.1)


def test_calibracao_atinge_alvo(rng):
    z = rng.standard_normal((2000, 3000))
    s = maximo_acumulado(estatistica_cusum(z, 0.5))
    h = calibrar_limiar(s, 200.0)
    rl, _ = comprimento_sequencia(s, h)
    assert rl.mean() == pytest.approx(200.0, rel=0.01)


def test_comprimento_sequencia_censura():
    s = np.array([[0.0, 0.0, 5.0], [0.0, 0.0, 0.0]])
    rl, cens = comprimento_sequencia(maximo_acumulado(s), 1.0)
    assert rl.tolist() == [3, 3]
    assert cens.tolist() == [False, True]


def test_modelo_recupera_phi_e_residuo_padronizado(rng):
    params = ParametrosMetrica(phi=0.5)
    sim = simular(params, 365 + 2000, 300, rng)
    x = matriz_planejamento(sim.calendario)
    ajuste = ajustar_modelo(sim.y[:, :365], x[:365])
    assert ajuste["phi"].mean() == pytest.approx(0.5, abs=0.03)
    assert ajuste["sigma_a"].mean() == pytest.approx(params.sigma_inovacao, rel=0.03)
    # primeiro ano de monitoramento: depois disso o erro de extrapolação da
    # tendência estimada passa a inflar a variância (efeito de estimação)
    z = padronizar(sim.y, sim.calendario, 365, "modelo")[:, :365]
    assert z.std() == pytest.approx(1.0, abs=0.05)
    # autocorrelação dentro de cada réplica (o viés comum da estimação de β
    # entre réplicas não é autocorrelação do processo)
    zc = z - z.mean(axis=1, keepdims=True)
    assert abs(np.mean(zc[:, 1:] * zc[:, :-1]) / np.mean(zc**2)) < 0.03


def test_falhas(rng):
    media = np.zeros(10)
    ruido = rng.standard_normal((2, 10))
    y = injetar_falha(media, ruido.copy(), 5, "degrau", 2.0, 0.5)
    np.testing.assert_allclose(y[:, 5:] - ruido[:, 5:], -1.0)
    y = injetar_falha(media, ruido.copy(), 5, "deriva", 1.0, 1.0)
    np.testing.assert_allclose(y[0, 5:] - ruido[0, 5:], -np.arange(1, 6))
    y = injetar_falha(media, ruido.copy(), 5, "congelamento")
    assert (y[:, 5:] == y[:, [4]]).all()
    y = injetar_falha(media, ruido.copy(), 5, "variancia", 3.0)
    np.testing.assert_allclose(y[:, 5:], 3 * ruido[:, 5:])


def test_deslocamentos_mudam_o_calendario_por_replica():
    params = ParametrosMetrica(phi=0.5, tendencia=0.0)
    desloc = np.array([0, 1, 5, 1])
    sim = simular(params, 400, 4, np.random.default_rng(1), deslocamentos=desloc)
    sim0 = simular(params, 400, 4, np.random.default_rng(1))
    np.testing.assert_array_equal(sim.ruido, sim0.ruido)  # ruído não depende das datas
    for r, d in enumerate(desloc):
        cal = sim.calendario_deslocado(int(d))
        assert cal["dia_semana"].iloc[0] == d % 7  # 2024-01-01 é segunda-feira
        assert cal["t"].iloc[0] == 0
        if d == 0:
            np.testing.assert_allclose(sim.media[r], sim0.media)
    assert sim.media[1, 0] == pytest.approx(params.nivel + params.efeito_dia_semana[1])
    grupos = sim.grupos_calendario()
    assert sorted(np.concatenate([g for g, _ in grupos]).tolist()) == [0, 1, 2, 3]
