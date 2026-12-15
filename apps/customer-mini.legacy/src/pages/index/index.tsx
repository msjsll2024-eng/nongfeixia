import React, { useEffect, useMemo } from 'react';
import { Image, ScrollView, Swiper, SwiperItem, Text, View } from '@tarojs/components';
import Taro, { useDidShow } from '@tarojs/taro';
import PublishPanel from '@/components/PublishPanel';
import { PublishForm } from '@/types';
import { useCustomerStore } from '@/store/useCustomerStore';
import { getUserRole } from '@/utils/role';
import { BannerItem } from '@/api';
import styles from './index.module.scss';

const defaultForm: PublishForm = {
  locationId: '',
  locationName: '',
  crop: '',
  acreage: '',
  serviceType: '',
  price: '',
  note: '',
};

const Index: React.FC = () => {
  const [publishVisible, setPublishVisible] = React.useState(false);
  const [form, setForm] = React.useState<PublishForm>(defaultForm);
  const { banners, serviceList, latestDemands, init, publishDemand, setActiveOrder, refreshHome } = useCustomerStore();

  useDidShow(() => {
    if (getUserRole() === 'pilot') {
      try { Taro.reLaunch({ url: '/pages/pilot/index' }); } catch {}
      return;
    }
    try {
      const latestInit = (window as any).__nfx_last_index_init_at || 0;
      const now = Date.now();
      if (now - latestInit < 1500) return;
      (window as any).__nfx_last_index_init_at = now;
    } catch {}
    init({ force: false }).catch(() => {});
  });

  React.useEffect(() => {
    if (getUserRole() === 'pilot') return;
    const t = setTimeout(() => {
      refreshHome().catch(() => {});
    }, 900);
    return () => clearTimeout(t);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  const bannerList = useMemo(() => {
    const src = (banners || []) as BannerItem[];
    return src.map(b => ({
      id: String(b.id),
      title: b.title || '',
      subtitle: b.sub_title || '',
      image: b.image_url || '',
      tone: (b.tone && b.tone.startsWith('#') ? ((parseInt(b.tone.slice(1), 16) > 0x888888) ? 'light' : 'dark') : 'dark') as 'light' | 'dark',
      targetId: b.target_id || '',
      linkType: b.link_type,
    })).filter(b => b.image);
  }, [banners]);

  const services = useMemo(() => {
    return (serviceList || []).slice(0, 4).map(s => {
      const bg =
        (s.name || s.category || '').includes('吊运') ? 'hoist' :
        (s.name || s.category || '').includes('巡检') ? 'inspect' :
        (s.name || s.category || '').includes('播撒') ? 'spread' : 'leaf';
      const icon =
        bg === 'hoist' ? '🪝' :
        bg === 'inspect' ? '🛩️' :
        bg === 'spread' ? '🌾' : '🌿';
      return {
        key: s.name || String(s.id || ''),
        label: s.name || '服务',
        bg,
        icon,
      };
    }).filter(s => s.key);
  }, [serviceList]);

  const demands = useMemo(() => {
    return (latestDemands || []).slice(0, 3).map((o, i) => {
      const statusMap: Record<string,string> = {
        pending_quote: '待报价',
        pending_pickup: '待接单',
        pending_supplement: '待补充',
        pending_confirm: '待确认',
        pending_start: '待开工',
        working: '作业中',
        pending_acceptance: '待验收',
        completed: '已完成',
        canceled: '已取消',
        platform_guarantee: '平台保障',
      };
      return {
        id: String(o.id),
        title: `${o.serviceType || ''}${o.crop ? ' · ' + o.crop : ''}`.trim() || '地块需求',
        meta: (o.locationName || '') + (o.acreage ? ` · ${o.acreage}亩` : ''),
        status: statusMap[o.status || ''] || '处理中',
        price: Number(o.selectedQuotePrice || o.price || 0),
        image: '',
        serviceType: o.serviceType,
        crop: o.crop,
        acreage: o.acreage,
      };
    });
  }, [latestDemands]);

  const handleChange = (field: keyof PublishForm, value: string) => {
    setForm(prev => ({ ...prev, [field]: value }));
  };

  const openPublish = (serviceType?: string) => {
    setForm(prev => ({
      ...prev,
      serviceType: serviceType || prev.serviceType || '飞防',
    }));
    setPublishVisible(true);
  };

  const handleSubmit = async () => {
    if (!form.acreage || !form.crop || !form.serviceType) {
      Taro.showToast({ title: '请补充亩数、作物和作业类型', icon: 'none' });
      return;
    }

    const result = await publishDemand(form);
    if (!result.success && result.duplicateOrder) {
      setActiveOrder(result.duplicateOrder.id);
      Taro.showModal({
        title: '当前位置已有需求',
        content: '该位置已有进行中的需求，可直接查看当前需求。',
        confirmText: '查看详情',
        cancelText: '稍后处理',
        success: modalResult => {
          if (modalResult.confirm) {
            Taro.navigateTo({ url: `/pages/order-detail/index?id=${result.duplicateOrder?.id}` });
          }
        },
      });
      return;
    }

    setPublishVisible(false);
    setForm(defaultForm);
    try { await refreshHome(); } catch {}
    Taro.showToast({ title: '需求发布成功', icon: 'success' });
  };

  const onBannerClick = (b: { linkType?: string; targetId?: string }) => {
    if (b.linkType === 'service' && b.targetId) {
      openPublish(b.targetId);
    } else {
      openPublish();
    }
  };

  const openDemand = (d: { id: string }) => {
    setActiveOrder(d.id);
    Taro.navigateTo({ url: `/pages/order-detail/index?id=${d.id}` });
  };

  const goProfile = () => {
    Taro.switchTab({ url: '/pages/profile/index' });
  };

  const goOrders = () => {
    Taro.switchTab({ url: '/pages/orders/index' });
  };

  return (
    <View className={styles.page}>
      <View className={styles.topBar}>
        <Text className={styles.brand}>叫个飞手</Text>
        <View className={styles.topActions}>
          <View className={styles.iconBtn} onClick={goOrders}>
            <View className={styles.searchIcon}>
              <View className={styles.searchRing} />
              <View className={styles.searchHandle} />
            </View>
          </View>
          <View className={styles.iconBtn} onClick={goProfile}>
            <View className={styles.msgIcon}>
              <View className={styles.msgBubble} />
              <View className={styles.msgTail} />
              <View className={styles.msgDot} />
            </View>
          </View>
        </View>
      </View>

      <ScrollView className={styles.body} scrollY enhanced showScrollbar={false}>
        <View className={styles.swiperWrap}>
          <Swiper
            className={styles.swiper}
            indicatorDots
            autoplay
            circular
            interval={3500}
            duration={500}
            indicatorColor='rgba(255,255,255,0.45)'
            indicatorActiveColor='#ffffff'
          >
            {bannerList.map(b => (
              <SwiperItem key={b.id} onClick={() => onBannerClick(b)}>
                <View style={{ position: 'relative' as any, width: '100%', height: '440rpx', borderRadius: '36rpx', overflow: 'hidden' }}>
                  <Image src={b.image} mode='aspectFill' style={{ width: '100%', height: '440rpx', borderRadius: '36rpx', display: 'block' }} />
                  <View style={{
                    position: 'absolute' as any, left: 0, right: 0, top: 0, bottom: 0,
                    background: 'linear-gradient(180deg, rgba(15,42,68,0) 42%, rgba(15,42,68,0.62) 100%)',
                    borderRadius: '36rpx',
                  }} />
                  <View style={{ position: 'absolute' as any, left: '40rpx', right: '40rpx', bottom: '48rpx' }}>
                    <Text style={{
                      display: 'block', color: '#fff', fontSize: '42rpx', fontWeight: 800,
                      lineHeight: 1.25, letterSpacing: '-0.5rpx', marginBottom: '14rpx',
                    }}>{b.title || '作业需求快速发布'}</Text>
                    {b.subtitle ? (
                      <Text style={{
                        display: 'block', color: 'rgba(255,255,255,0.86)', fontSize: '26rpx',
                        lineHeight: 1.5,
                      }}>{b.subtitle}</Text>
                    ) : null}
                  </View>
                </View>
              </SwiperItem>
            ))}
          </Swiper>
        </View>

        <View className={styles.mainBtnRow}>
          <View className={[styles.mainBtn, styles.mainBtnBlue].join(' ')} onClick={() => openPublish()}>
            <View className={styles.mainBtnLabel}>
              <Text className={styles.mainBtnText}>发布作业需求</Text>
              <View style={{ height: '12rpx' }} />
              <Text style={{ color: 'rgba(255,255,255,0.86)', fontSize: '24rpx', lineHeight: 1.4 }}>30秒填写，飞手报价</Text>
            </View>
            <View className={styles.mainBtnIcon}>
              <View className={styles.docIcon}>
                <View className={styles.docLine} />
                <View className={styles.docLine} />
                <View className={styles.docLine} />
              </View>
            </View>
          </View>
          <View className={[styles.mainBtn, styles.mainBtnGreen].join(' ')} onClick={goOrders}>
            <View className={styles.mainBtnLabel}>
              <Text className={styles.mainBtnText}>查看我的任务</Text>
              <View style={{ height: '12rpx' }} />
              <Text style={{ color: 'rgba(255,255,255,0.86)', fontSize: '24rpx', lineHeight: 1.4 }}>报价·进度·验收统一管理</Text>
            </View>
            <View className={styles.mainBtnIcon}>
              <View className={styles.orderIcon}>
                <View className={styles.orderTop} />
                <View className={styles.orderLine} />
                <View className={styles.orderLine} />
              </View>
            </View>
          </View>
        </View>

        <View className={styles.section}>
          <View className={styles.serviceRow}>
            {services.map(s => (
              <View key={s.key} className={styles.serviceCard} onClick={() => openPublish(s.key)}>
                <View className={[styles.serviceIcon, styles[`serviceIcon${s.bg.charAt(0).toUpperCase()}${s.bg.slice(1)}`]].join(' ')}>
                  <View className={styles.serviceDot} />
                  <View className={styles.serviceStem} />
                  <Text style={{ fontSize: '46rpx', lineHeight: 1 }}>{s.icon}</Text>
                </View>
                <Text className={styles.serviceLabel}>{s.label}</Text>
              </View>
            ))}
          </View>
        </View>

        <View className={styles.section}>
          <View className={styles.sectionHead}>
            <Text className={styles.sectionTitle}>最新作业需求</Text>
            <Text style={{ fontSize: '26rpx', color: '#19b56b', fontWeight: 600 }} onClick={goOrders}>查看全部 ›</Text>
          </View>
          <ScrollView className={styles.demandScroll} scrollX enhanced showScrollbar={false}>
            <View className={styles.demandRow}>
              {(demands as any[]).map((d: any) => (
                <View key={d.id} className={styles.demandCard} onClick={() => openDemand(d)}>
                  <Image className={styles.demandImage} src={d.image} mode='aspectFill' />
                  <View className={styles.demandBody}>
                    <Text className={styles.demandTitle}>{d.title}</Text>
                    <Text className={styles.demandMeta}>{d.meta}</Text>
                    <View className={styles.demandFoot}>
                      <Text className={styles.demandStatus}>{d.status}</Text>
                      {d.price ? <Text className={styles.demandPrice}>¥{d.price}</Text> : null}
                    </View>
                  </View>
                </View>
              ))}
            </View>
          </ScrollView>
        </View>

        <View style={{ height: '160rpx' }} />
      </ScrollView>

      <PublishPanel
        visible={publishVisible}
        form={form}
        onClose={() => setPublishVisible(false)}
        onSubmit={handleSubmit}
        onChange={handleChange}
      />
    </View>
  );
};

export default Index;
