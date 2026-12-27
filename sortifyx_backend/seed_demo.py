# seed_demo.py — run from inside sortifyx_backend with: python seed_demo.py
from datetime import datetime, timedelta
import random
from app import app
from database import db, User, Scan, PointsTransaction, Badge, UserBadge, WasteCategory

PTS = {'plastic':10,'metal':15,'glass':15,'paper':10,'cardboard':10,'organic':5,'non_recyclable':3}

with app.app_context():
    # 0) sanity: categories must exist (seeded by init_db). If empty, stop.
    cats = WasteCategory.query.all()
    print('Categories in DB:', [c.category_name for c in cats])
    if not cats:
        raise SystemExit('No waste_categories found. Run "python app.py" once to seed, then re-run this.')

    # map category_name -> id, and keep only names that actually exist
    name_to_id = {c.category_name: c.id for c in cats}
    usable = [n for n in PTS if n in name_to_id]
    print('Usable categories:', usable)

    # 1) demo user
    demo = User.query.filter_by(username='demo').first()
    if not demo:
        demo = User(username='demo', email='demo@sortifyx.com', is_admin=False, is_active=True)
        demo.set_password('demo123')
        db.session.add(demo); db.session.commit()

    # avoid piling up scans if you run twice
    Scan.query.filter_by(user_id=demo.id).delete()
    PointsTransaction.query.filter_by(user_id=demo.id).delete()
    UserBadge.query.filter_by(user_id=demo.id).delete()
    db.session.commit()

    # 2) ~20 scans across categories, spread over the last 10 days
    total_pts = 0
    for i in range(20):
        cat = random.choice(usable)
        pts = PTS[cat]
        total_pts += pts
        when = datetime.utcnow() - timedelta(days=random.randint(0,10), hours=random.randint(0,23))
        s = Scan(user_id=demo.id,
                 category_id=name_to_id[cat],
                 confidence=round(random.uniform(0.80,0.97),2),
                 points_earned=pts,
                 image_path=None,
                 created_at=when)
        db.session.add(s)
        db.session.add(PointsTransaction(user_id=demo.id, points=pts,
                       transaction_type='scan',
                       description=f'{cat.capitalize()} scan', created_at=when))
    demo.total_scans = 20
    demo.total_points = total_pts
    demo.accuracy = 90.0
    db.session.commit()

    # 3) award the first badges the user qualifies for
    for b in Badge.query.order_by(Badge.points_required).all():
        if demo.total_points >= (b.points_required or 0) and demo.total_scans >= (b.scans_required or 0):
            if not UserBadge.query.filter_by(user_id=demo.id, badge_id=b.id).first():
                db.session.add(UserBadge(user_id=demo.id, badge_id=b.id, earned_at=datetime.utcnow()))
                db.session.add(PointsTransaction(user_id=demo.id, points=0,
                               transaction_type='badge', description=f'Earned badge: {b.name}'))
    db.session.commit()

    # 4) one redemption so the "Spent" tab isn't empty
    if demo.total_points >= 150:
        db.session.add(PointsTransaction(user_id=demo.id, points=-150,
                       transaction_type='redemption', description='Redeemed: RM5 e-wallet credit'))
        demo.total_points -= 150
        db.session.commit()

    # 5) dummy users + one pending reset request
    for name in ['test1','test2']:
        if not User.query.filter_by(username=name).first():
            u = User(username=name, email=f'{name}@sortifyx.com', is_active=True)
            u.set_password('test123'); db.session.add(u)
    db.session.commit()
    t1 = User.query.filter_by(username='test1').first()
    if hasattr(t1, 'reset_requested'):
        t1.reset_requested = True
        t1.reset_requested_at = datetime.utcnow()
        db.session.commit()

    print(f'\nSeeded: demo/demo123 with {demo.total_scans} scans, {demo.total_points} pts, badges, 1 redemption, 2 dummy users, 1 reset request.')