import React from 'react';
import { Button, Input, Picker, Text, Textarea, View } from '@tarojs/components';
import { cropOptions, serviceOptions } from '@/data/mock';
import { PublishForm } from '@/types';
import styles from './index.module.scss';

interface Props {
  visible: boolean;
  form: PublishForm;
  onClose: () => void;
  onSubmit: () => void;
  onChange: (field: keyof PublishForm, value: string) => void;
}

const PLACEHOLDER = ['暂无选项，请后台配置'];

const PublishPanel: React.FC<Props> = ({ visible, form, onClose, onSubmit, onChange }) => {
  if (!visible) return null;

  const services = Array.isArray(serviceOptions) ? serviceOptions.filter(Boolean) : [];
  const crops = Array.isArray(cropOptions) ? cropOptions.filter(Boolean) : [];
  const cropRange = crops.length > 0 ? crops : PLACEHOLDER;

  return (
    <View className={styles.overlay}>
      <View className={styles.header}>
        <Text className={styles.back} onClick={onClose}>
          返回
        </Text>
        <View className={styles.fakeInput}>
          <Text className={styles.fakePlaceholder}>输入作业需求</Text>
        </View>
      </View>

      <View className={styles.sheet}>
        <View className={styles.block}>
          <Text className={styles.label}>当前定位</Text>
          <View className={styles.inlineRow}>
            <Text className={styles.locationName}>{form.locationName || '未选择定位'}</Text>
            <Text className={styles.changeBtn}>地图选点更改</Text>
          </View>
        </View>

        <View className={styles.block}>
          <Text className={styles.label}>作业类型</Text>
          {services.length ? (
            <View className={styles.tags}>
              {services.map(item => (
                <Text
                  key={item}
                  className={item === form.serviceType ? styles.tagActive : styles.tag}
                  onClick={() => onChange('serviceType', item)}
                >
                  {item}
                </Text>
              ))}
            </View>
          ) : (
            <View className={styles.emptyHint}>
              <Text className={styles.emptyHintText}>暂无作业类型，请后台配置</Text>
            </View>
          )}
        </View>

        <View className={styles.block}>
          <Text className={styles.label}>亩数</Text>
          <Input
            type='digit'
            value={form.acreage}
            className={styles.input}
            placeholder='请输入亩数'
            onInput={event => onChange('acreage', event.detail.value)}
          />
        </View>

        <View className={styles.block}>
          <Text className={styles.label}>作物</Text>
          <Picker
            mode='selector'
            range={cropRange}
            disabled={crops.length === 0}
            onChange={event => {
              if (crops.length === 0) return;
              const v = crops[Number(event.detail.value)] || crops[0] || '';
              onChange('crop', v);
            }}
          >
            <View className={styles.selector}>{form.crop || (crops.length ? '请选择作物' : '暂无作物选项')}</View>
          </Picker>
        </View>

        <View className={styles.block}>
          <Text className={styles.label}>价格（可不填）</Text>
          <Input
            type='digit'
            value={form.price}
            className={styles.input}
            placeholder='不填也能发布'
            onInput={event => onChange('price', event.detail.value)}
          />
          <Text className={styles.priceHint}>本地参考：80-110元/亩</Text>
        </View>

        <View className={styles.block}>
          <Text className={styles.label}>更多说明（选填）</Text>
          <Textarea
            value={form.note}
            className={styles.textarea}
            placeholder='简单描述病虫害、施肥或地形情况'
            maxlength={80}
            onInput={event => onChange('note', event.detail.value)}
          />
        </View>
      </View>

      <View className={styles.footer}>
        <Button className={styles.submit} onClick={onSubmit}>
          立即发布需求
        </Button>
      </View>
    </View>
  );
};

export default PublishPanel;
