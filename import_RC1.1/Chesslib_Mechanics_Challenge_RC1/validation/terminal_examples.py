#!/usr/bin/env python3
"""Contrôle indépendant des exemples terminaux de v0.17 avec python-chess.
Le test is_insufficient_material n'est pas un décideur de DeadPosition.
Les certificats généraux relèvent des preuves Lean, pas de ce script.
"""
import argparse
import json
from pathlib import Path
import chess


def require(condition, message):
    if not condition:
        raise RuntimeError(message)


def board(fen):
    b = chess.Board(fen)
    require(b.is_valid(), f"FEN non valide : {fen}")
    return b


def step(b, uci):
    m = chess.Move.from_uci(uci)
    require(m in b.legal_moves, f"Coup non légal : {uci} depuis {b.fen()}")
    b.push(m)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--out', type=Path, required=True)
    args = ap.parse_args()
    require(chess.__version__ == '1.11.2', 'Version python-chess différente de 1.11.2')
    patterns = [
        ('rois_seuls', '7k/8/8/8/8/8/8/K7 w - - 0 1'),
        ('fou_isole', '7k/8/8/8/8/8/8/K1B5 w - - 0 1'),
        ('cavalier_isole', '7k/8/8/8/8/8/8/KN6 w - - 0 1'),
        ('fous_meme_couleur', '5b1k/8/8/8/8/4B3/8/K1B5 w - - 0 1'),
    ]
    records = []
    for name, fen in patterns:
        b = board(fen)
        v = b.is_insufficient_material()
        require(v, name + ': matériel non reconnu insuffisant')
        records.append({'case': name, 'fen': fen, 'insufficient_material': v})
    pre = board('k7/2K5/2N5/3N4/8/8/8/8 w - - 0 1')
    step(pre, 'd5b6')
    require(pre.is_checkmate(), 'Mat à deux cavaliers non reconnu')
    records.append({'case': 'two_knights_mate_step', 'move': 'd5b6', 'final_fen': pre.fen(), 'checkmate': True})
    root = board('2N5/kN6/8/8/K7/8/8/8 b - - 0 1')
    cap = root.copy(); step(cap, 'a7b7')
    require(cap.is_insufficient_material(), 'Capture défensive non reconnue insuffisante')
    records.append({'case': 'branch_capture_dead', 'moves': ['a7b7'], 'final_fen': cap.fen(), 'insufficient_material': True})
    mat = root.copy(); step(mat, 'a7a6'); step(mat, 'b7c5')
    require(mat.is_checkmate(), 'Branche de mat non reconnue')
    records.append({'case': 'branch_mate_checkmate', 'moves': ['a7a6', 'b7c5'], 'final_fen': mat.fen(), 'checkmate': True})
    report = {'python_chess': chess.__version__, 'cases': len(records), 'records': records, 'status': 'OK'}
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(report, indent=2, ensure_ascii=False)+'\n')
    print(json.dumps(report, indent=2, ensure_ascii=False))

if __name__ == '__main__':
    main()
